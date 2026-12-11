local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local TimerClass = require(ReplicatedStorage.Shared.Modules.TimerClass)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local Animator = {}
Animator.__index = Animator

local random = Random.new()

local function specialZap(data, beams, folder)
	local magnitude = (data.Start - data.End).Magnitude
	local v = magnitude / math.clamp(math.floor(magnitude / 4), 3, 1e999)

	local v2 = #beams

	local part = Instance.new("Part")
	part.Anchored = true
	part.Transparency = 1
	part.CanCollide = false

	part.Size = Vector3.new(0, 0, magnitude)
	part.CFrame = CFrame.new(data.Start, data.End) * CFrame.new(0, 0, -magnitude / 2)
	part.Parent = workspace.CurrentCamera
	local v3 = {}

	local function fn(i) -- 2 equivalent calls inferred from this helper
		local v4 = v * i
		local attachment = Instance.new("Attachment")
		attachment.Name = "Node" .. i
		attachment.Position = Vector3.new(0, 0, -magnitude / 2 + v4)
		attachment.Parent = part
		return attachment
	end

	for i = 1, data.Bursts do
		table.insert(v3, {})
		local v4 = v3[i]
		table.insert(v4, fn(0)) -- inferred equivalent call

		local v5 = data.Lifetime * random:NextNumber(0.2, 1)

		for j = 1, v2 do
			local attachment = fn(j) -- inferred equivalent call
			local item = beams[j]

			item.Enabled = true
			item.FaceCamera = true
			item.Attachment0 = data.startAttachment or v3[i][j]
			item.Attachment1 = attachment
			item.Parent = part
			folder.Parent = part
			folder.CFrame = attachment.WorldCFrame

			for _, emitter in ipairs(folder:GetDescendants()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			TweenService:Create(item, TweenInfo.new(v5, Enum.EasingStyle.Cubic, Enum.EasingDirection.In, 0, false, 0), {
				Width0 = 0,
				Width1 = 0
			}):Play()
			table.insert(v3[i], attachment)

			TimescaleUtilities.Delay(data.Lifetime, function()
				part:Destroy()
			end)
		end
	end
end

function Animator:Initialize()
	self._weaponHandles = {}
	self._animations = {}
	self._adsTimer = nil

	self:_updateAnimations()
	self:_updateWeaponStarts()
	self.OnUpgrade:Connect(function(p)
		self:_updateAnimations()

		if p >= 4 then
			self:_updateWeaponStarts()
		end
	end)

	if self.Model.Name == "Classic" then
		local weapon = self.Model:FindFirstChild("Weapon")

		if weapon then
			weapon:Destroy()
		end
	elseif self.Model.Name == "Jellyfish" then
		self._beam04 = self.Model:WaitForChild("JellyfishBeam04")
		self._beam5 = self.Model:WaitForChild("JellyfishBeam5")
		self._beam04.Parent = nil
		self._beam5.Parent = nil

		self._hit04 = self.Model:WaitForChild("JellyfishHitLevel04")
		self._hit5 = self.Model:WaitForChild("JellyfishHitLevel5")
		self._hit04.Parent = nil
		self._hit5.Parent = nil
	end

	if not self.FBXModel then
		SharedControllerFunctions.RegisterJoints(self, {
			self.Model.Torso["Left Shoulder"],
			self.Model.Torso["Right Shoulder"]
		})
	end

	self.Executables = {
		Bolt = function(list)
			if #list <= 0 then
				return
			end

			local item = list[1]
			local primaryPart = item and item.PrimaryPart

			if not (item or primaryPart) then
				return
			end

			self:Fire(item)

			local weapon = self.Model:FindFirstChild("Weapon")
			local weapon2 = weapon and weapon:FindFirstChild("Weapon")

			local configuration = weapon2 and weapon2:FindFirstChild("Configuration")
			local fireDelay = configuration and configuration:GetAttribute("FireDelay")

			if typeof(fireDelay) == "number" and fireDelay > 0 then
				self:Wait(fireDelay)
			end

			if #self._weaponHandles > 0 then
				for _, weaponHandle in ipairs(self._weaponHandles) do
					if not (weaponHandle and weaponHandle:IsDescendantOf(workspace)) then
						continue
					end

					local start = weaponHandle.Start

					local color = Color3.fromRGB(0, 170, 255)

					if self.Model.Name == "Classic" and self:GetLevel() == 5 then
						color = Color3.fromRGB(132, 0, 255)
					end

					if self.Model.Name == "Jellyfish" then
						local function shoot(primaryPart2)
							local clone

							if self:GetLevel() == 5 then
								clone = self._beam5:Clone()
							else
								clone = self._beam04:Clone()
							end

							local beams = {}

							for _, beam in ipairs(clone:GetDescendants()) do
								if not beam:IsA("Beam") then
									continue
								end

								beam.Enabled = true
								table.insert(beams, beam)
							end

							local v = {
								Color = color,
								Start = start.WorldPosition,
								End = primaryPart2.Position,
								Lifetime = 0.5,
								Offset = random:NextNumber(0.25, 0.5),
								minWidth = 0.1,
								maxWidth = 0.2,
								Bursts = 2,
								startAttachment = start
							}
							local v2

							if self:GetLevel() == 5 then
								v2 = self._hit5:Clone()
							else
								v2 = self._hit04:Clone()
							end

							specialZap(v, beams, v2)

							clone:Destroy()
						end
						shoot(primaryPart)
						local primaryPart2 = #list > 1 and list[#list].PrimaryPart

						if primaryPart2 then
							shoot(primaryPart2)
						end
					else
						local v = {
							Color = color,
							Start = start.WorldPosition,
							End = primaryPart.Position,
							Lifetime = 0.5,
							Offset = random:NextNumber(0.25, 0.5),
							minWidth = 0.1,
							maxWidth = 0.2,
							Bursts = 2
						}

						Laser:Lightning(v)
						local primaryPart2 = #list > 1 and list[#list].PrimaryPart

						if primaryPart2 then
							v.Start = primaryPart.Position
							v.End = primaryPart2.Position
							Laser:Lightning(v)
						end
					end
				end
			else
				local weapon3 = self.Model:FindFirstChild("Weapon")

				if not weapon3 then
					return
				end

				local weapon4 = weapon3:FindFirstChild("Weapon")

				if not weapon4 then
					return
				end

				local configuration2 = weapon4:FindFirstChild("Configuration")

				if not configuration2 then
					return
				end

				local attachments = configuration2:FindFirstChild("Attachments")

				if not attachments then
					return
				end

				local start = attachments:FindFirstChild("Start")

				if not (start and start.Value) then
					return
				end

				local v = {
					Color = Color3.fromRGB(214, 8, 255),
					Start = start.Value.WorldPosition,
					End = primaryPart.Position,
					Lifetime = 0.5,
					Offset = random:NextNumber(0.25, 0.5),
					minWidth = 0.1,
					maxWidth = 0.2,
					Bursts = 2
				}

				Laser:Lightning(v)
				local primaryPart2 = #list > 1 and list[#list].PrimaryPart

				if primaryPart2 then
					v.Start = primaryPart.Position
					v.End = primaryPart2.Position
					Laser:Lightning(v)
				end
			end
		end,
		Shock = function(instance, p)
			local seizure = self.Model.Animations.Seizure
			local v = Animation.new({ Track = seizure, Target = instance.AnimationController })

			local electric = ReplicatedStorage.Assets.Effects.Particles.Electric
			local clones = {}

			for _, child in pairs(electric.Effect:GetChildren()) do
				local clone = child:Clone()
				clone.Parent = instance:FindFirstChild("Torso") or instance.PrimaryPart
				Debris:AddItem(clone, p + 1)
				table.insert(clones, clone)
			end

			v:Play()
			v.Controller:AdjustWeight(p / 2, p / 4)

			TimescaleUtilities.Delay(p, function()
				v:Stop(p)

				for _, v2 in pairs(clones) do
					if v2 ~= nil then
						v2.Enabled = false
					end
				end
			end)
		end
	}
end

function Animator:_updateAnimations()
	local animations = self.Model.Animations
	local animationController = self.Model.AnimationController

	local function handleAnim(name, track)
		local v = Animation.new({
			Track = track,
			Target = animationController,
			IgnorePriority = true
		})

		self.Maid:Mark(v)

		local ads = self._animations.ADS
		self._animations[name] = v

		if name == "ADS" and ads and ads.Controller and ads.Controller.IsPlaying then
			ads:Stop()
			v:Play()
		end
	end

	for _, folder in ipairs(animations:GetChildren()) do
		if not folder:IsA("Folder") then
			continue
		end

		for _, child in ipairs(folder:GetChildren()) do
			if child:IsA("Animation") then
				if tonumber(child.Name) == self.Upgrade then
					handleAnim(child.Parent.Name, child)
				end
			elseif child:IsA("Folder") then
				for _, animation in ipairs(child:GetChildren()) do
					if not (animation:IsA("Animation") and tonumber(child.Name) == self.Upgrade) then
						continue
					end

					handleAnim(animation.Name, animation)
				end
			end
		end
	end
end

function Animator:_updateWeaponStarts()
	table.clear(self._weaponHandles)
	local level = self:GetLevel()

	local function getNumberAttribute(instance, ...)
		for _, attributeName in ipairs({ ... }) do
			local attribute = instance:GetAttribute(attributeName)

			if typeof(attribute) == "number" then
				return attribute
			end
		end

		return nil
	end

	local function shouldUseHandleForLevel(p): boolean -- 2 equivalent calls inferred from this helper
		local numberAttribute = getNumberAttribute(p, "LevelMin")
		local numberAttribute2 = getNumberAttribute(p, "LevelMax")

		if numberAttribute and level < numberAttribute or numberAttribute2 and numberAttribute2 < level then
			return false
		end

		return true
	end

	if self.Model.Name == "Classic" then
		local level2 = self:GetLevel()

		table.insert(
			self._weaponHandles,
			self.Model:FindFirstChild(({ [5] = "Tesla3Core", [4] = "Tesla2Core" })[level2] or "TeslaCore", true)
		)

		for _, weaponHandle in self._weaponHandles do
			if not (weaponHandle and weaponHandle:IsDescendantOf(workspace)) then
				continue
			end

			local children = {}

			for _, child in weaponHandle:GetChildren() do
				if child.Name == "Start" then
					table.insert(children, child)
				end
			end

			for _, folder in children do
				for _, emitter in pairs(folder:GetDescendants()) do
					if not emitter:IsA("ParticleEmitter") then
						continue
					end

					local v = emitter
					task.defer(function()
						v.Enabled = false
					end)
				end
			end
		end
	elseif self.Model.Name == "Jellyfish" then
		local boneVFX = self.BoneVFX

		if boneVFX then
			for _, attachment in ipairs(boneVFX:GetDescendants()) do
				if not (attachment:IsA("Attachment") and attachment.ClassName ~= "Bone" and string.match(attachment.Name, "^Handle") and shouldUseHandleForLevel(attachment)) then -- inferred equivalent call
					continue
				end

				table.insert(self._weaponHandles, attachment)
			end
		end
	else
		local folder

		if self.BoneVFX then
			folder = self.BoneVFX
		elseif self.FBXModel then
			folder = self.Model:FindFirstChild("RootPart")
		else
			folder = self.Model:FindFirstChild("Weapon")
		end

		if self.FBXModel and not self.Model:FindFirstChild("RootPart") then
			folder = nil
		end

		if folder then
			for _, descendant in ipairs(folder:GetDescendants()) do
				if not ((descendant:IsA("BasePart") or descendant:IsA("Attachment")) and string.match(descendant.Name, "^Handle")) then
					continue
				end

				if not (descendant:FindFirstChild("Start") and shouldUseHandleForLevel(descendant)) then -- inferred equivalent call
					continue
				end

				table.insert(self._weaponHandles, descendant)
			end
		end
	end
end

function Animator:Face(p)
	local primaryPart = self.Model.PrimaryPart

	primaryPart.CFrame = CFrame.new(primaryPart.Position, (Vector3.new(p.X, primaryPart.Position.Y, p.Z)))
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local head = instance:FindFirstChild("Head")
	local torso = instance:FindFirstChild("Torso")

	local position = torso and torso.Position or primaryPart.Position
	local v

	if head then
		v = head.Position or position
	else
		v = position
	end

	local ads = self._animations.ADS

	if ads then
		if self._adsTimer then
			self._adsTimer:Destroy()
		end

		local electroshockerADS = TimerClass.new("ElectroshockerADS", 5)
		self.Maid:Mark(electroshockerADS.OnFinish:Connect(function()
			self._animations.Transition:Play()
			self._animations.ADS:Stop()
		end))
		self._adsTimer = electroshockerADS

		ads:Play()
	end

	if self._animations.Fire then
		self._animations.Fire:Play()
	end

	if #self._weaponHandles > 0 then
		for _, weaponHandle in ipairs(self._weaponHandles) do
			local start = weaponHandle:FindFirstChild("Start")

			if not (start and weaponHandle:IsDescendantOf(workspace)) then
				continue
			end

			EmitterManager.manualEmit(start)

			local fire = weaponHandle:FindFirstChild("Fire")

			if not (fire and fire:IsA("Sound")) then
				continue
			end

			local v2 = string.match(fire.SoundId or "", "%d+")
			local id = v2 and tonumber(v2)

			if id then
				EasySound.Play({
					id = id,
					volume = 0.5,
					playbackSpeed = random:NextNumber(fire.PlaybackSpeed * 0.9, fire.PlaybackSpeed * 1.2),
					destroyOnEnd = true,
					parent = weaponHandle,
					soundGroupName = "Towers"
				})
			end
		end
	elseif self.FBXModel then
		local weapon = self.Model:FindFirstChild("Weapon")

		if weapon then
			local configuration = weapon:FindFirstChild("Weapon"):FindFirstChild("Configuration")

			if configuration then
				local attachments = configuration:FindFirstChild("Attachments")

				if attachments then
					local start = attachments:FindFirstChild("Start")

					if start and start.Value then
						local value = start.Value
						EmitterManager.manualEmit(value)
					end
				end

				local sounds = configuration:FindFirstChild("Sounds")

				if sounds then
					local fire = sounds:FindFirstChild("Fire")

					if fire and fire.Value then
						local value = configuration.Sounds.Fire.Value

						if value and value:IsA("Sound") then
							local v2 = string.match(value.SoundId or "", "%d+")
							local id = v2 and tonumber(v2)

							if id then
								EasySound.Play({
									id = id,
									parent = value.Parent,
									volume = 0.5,
									playbackSpeed = random:NextNumber(
										value.PlaybackSpeed * 0.9,
										value.PlaybackSpeed * 1.2
									),
									destroyOnEnd = true,
									soundGroupName = "Towers"
								})
							end
						end
					end
				end
			end
		end
	end

	self:Face(position)
	SharedControllerFunctions.AimArmsAt(self, position)
	SharedControllerFunctions.AimHeadAt(self, v)
end

return Animator