local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)
local CurrentCamera = workspace.CurrentCamera
local random = Random.new()
local Animator = {}
Animator.__index = Animator

function Animator:_cancelFaceTween()
	if self._faceTween then
		self._faceTween:Cancel()
		self._faceTween = nil
	end
end

function Animator:_setSwingTrails(enabled: boolean)
	local weapon = self.Model:FindFirstChild("Weapon")
	local weapon2 = weapon and weapon:FindFirstChild("Weapon")

	if not weapon2 then
		return
	end

	local v

	if self.FBXModel then
		v = weapon2:GetDescendants()
	else
		v = weapon2.Handle:GetChildren()
	end

	for _, trail in v do
		if trail:IsA("Trail") then
			trail.Enabled = enabled
		end
	end
end

function Animator:_stopSwingEffects()
	if self._swingTrailThread then
		task.cancel(self._swingTrailThread)
		self._swingTrailThread = nil
	end

	self:_setSwingTrails(false)
end

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")
	local head

	if self.FBXModel then
		head = self.Model.PrimaryPart:FindFirstChild("Head", true)
	else
		head = self.Model.Head
	end

	assert(head, "Sledger rig is missing its Head sound container")
	local v = { head.Hit1, head.Hit2, head.Hit3 }
	local v2 = { head.Swing1, head.Swing2, head.Swing3 }

	local function playSwingSound(swing: number)
		EasySound.Play({
			id = v2[swing].SoundId,
			parent = self.Model.PrimaryPart,
			playbackSpeed = random:NextNumber(0.8, 1.2),
			volume = 0.5,
			destroyOnEnd = true,
			audioGroup = "Towers"
		})
	end

	local maxVFX = self.Model:FindFirstChild("MaxVFX")

	if maxVFX then
		local primaryPart = self.Model.PrimaryPart
		self._maxVFXOffset = (primaryPart.CFrame + Vector3.new(0, primaryPart.HeightOffset.CFrame.Y, 0)):ToObjectSpace(maxVFX:GetPivot())
	end

	self._animations = {}

	if not self.FBXModel then
		for _, animation in ipairs(animations:GetDescendants()) do
			if not animation:IsA("Animation") then
				continue
			end

			local v3 = animation.Name
			local name = animation.Parent.Name

			if not tonumber(name) then
				v3 = name
			end

			local v4 = Animation.new({
				Target = animationController,
				Track = animation,
				Preload = true
			})

			if string.match(v3, "^Slash") then
				self.Maid:Mark(v4.Controller:GetMarkerReachedSignal("Trail"):Connect(function(p: string)
					if p ~= "true" then
						self:_setSwingTrails(false)

						return
					end

					local swing = self.Replicator:Get("Swing") or 1
					self:_setSwingTrails(true)
					playSwingSound(swing)
				end))
			end

			self._animations[v3] = v4
		end
	end

	self.Executables = {
		Swing = function(vector3: Vector3, flag: boolean?, p: number?)
			local swing = self.Replicator:Get("Swing") or 1
			local v3

			if self.FBXModel then
				v3 = self:GetAnimation(`Slash{swing}`)
			else
				v3 = self._animations[`Slash{swing}`]
			end

			assert(v3, `Missing Sledger Slash{swing} animation`)
			local v4 = v3:Play()
			local cooldown = self:GetCooldown()
			local halfCooldown = cooldown / 2
			v3:AdjustSpeed(1 / (cooldown / v4.Length))

			if self.FBXModel then
				self:_stopSwingEffects()
				self:_setSwingTrails(true)
				playSwingSound(swing)
				self._swingTrailThread = TimescaleUtilities.Delay(halfCooldown, function()
					self._swingTrailThread = nil
					self:_setSwingTrails(false)
				end)
			end

			local faceTarget = self:_faceTarget(vector3, halfCooldown)

			if flag then
				TimescaleUtilities.Delay(halfCooldown, function()
					self:_createIceSpikes(
						faceTarget + Vector3.new(0, self.Model.PrimaryPart.HeightOffset.CFrame.Y, 0),
						p
					)
				end)
			end
		end,
		Face = function(vector3: Vector3)
			self:_faceTarget(vector3, 0.2)
		end,
		Hit = function(worldPosition: Vector3, p: number, flag: boolean)
			local attachment

			if self.FBXModel then
				attachment = self.Model.Weapon.Weapon.Configuration.Hit.Value
			else
				attachment = self.Model.Handle.Hit
			end

			assert(attachment and attachment:IsA("Attachment"), "Sledger weapon is missing its Hit attachment")
			local clone = attachment:Clone()
			clone.Parent = workspace.Terrain
			clone.WorldPosition = worldPosition
			EmitterManager.manualEmit(clone)
			TimescaleUtilities.Delay(1, function()
				clone:Destroy()
			end)

			if flag then
				local soundId = head.Crit.SoundId
				EasySound.Play({
					id = soundId,
					position = worldPosition,
					playbackSpeed = random:NextNumber(0.8, 1.2),
					volume = 0.5,
					destroyOnEnd = true,
					audioGroup = "Towers"
				})

				if self:GetLevel() >= 5 then
					EmitterManager.Emit("SnowballAoeBlast", CFrame.new(worldPosition), 0.5)
				end
			else
				EasySound.Play({
					id = v[p].SoundId,
					position = worldPosition,
					playbackSpeed = random:NextNumber(0.8, 1.2),
					volume = 0.5,
					destroyOnEnd = true,
					audioGroup = "Towers"
				})
			end
		end,
		AreaIndicator = function(desiredAngle: number, radius: number, lifeTime: number)
			if UpgradesStore.getState().model ~= self.Model then
				return
			end

			local guid = HttpService:GenerateGUID(false)
			AreaIndicatorStore.create(guid, {
				type = "normal",
				radius = radius,
				initialAngle = 0,
				desiredAngle = desiredAngle,
				color3 = Color3.fromRGB(255, 255, 255),
				cframe = CFrame.new(-self.Model.PrimaryPart.HeightOffset.Position),
				tweenInfo = TweenInfo.new(0.25),
				lifeTime = lifeTime,
				basePart = self.Model.PrimaryPart
			})

			self:Wait(lifeTime + 1)
			AreaIndicatorStore.remove(guid)
		end
	}

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Position"):Connect(function()
		self:_cancelFaceTween()

		if self.FBXModel then
			self:_stopSwingEffects()
		end
	end))

	if self.FBXModel then
		self.Maid:Mark(self.OnUpgrade:Connect(function()
			self:_stopSwingEffects()
		end))
		self.Maid:Mark(function()
			self:_stopSwingEffects()
			self:_cancelFaceTween()
		end)
	end
end

function Animator:_faceTarget(vector3: Vector3, duration: number)
	local primaryPart = self.Model.PrimaryPart or self.Model:FindFirstChild("HumanoidRootPart")

	if not primaryPart then
		return CFrame.new()
	end

	self:_cancelFaceTween()

	local cframe = CFrame.new(primaryPart.CFrame.Position, (Vector3.new(vector3.X, primaryPart.Position.Y, vector3.Z)))

	if duration <= 0 then
		primaryPart.CFrame = cframe
		return cframe
	end

	local tween = TweenService:Create(primaryPart, TweenInfo.new(duration), { CFrame = cframe })
	self._faceTween = tween
	tween.Completed:Connect(function()
		if self._faceTween == tween then
			self._faceTween = nil
		end
	end)
	tween:Play()

	return cframe
end

function Animator:_createIceSpikes(cframe: CFrame, p: number)
	local maxVFX = self.Model:FindFirstChild("MaxVFX")

	if maxVFX and self._maxVFXOffset then
		local clone = maxVFX:Clone()
		clone:PivotTo(cframe * self._maxVFXOffset)
		clone.Parent = CurrentCamera
		local max = 0

		for _, emitter in clone:GetDescendants() do
			if emitter:IsA("ParticleEmitter") then
				max = math.max(max, emitter.Lifetime.Max)
			end
		end

		TimescaleUtilities.Delay(max + 1, function()
			clone:Destroy()
		end)

		local sound = clone:FindFirstChild("Sound")

		if sound and sound:IsA("Sound") then
			EasySound.Play({
				id = sound.SoundId,
				parent = sound.Parent,
				playbackSpeed = random:NextNumber(0.8, 1.2),
				volume = 0.5,
				destroyOnEnd = true,
				audioGroup = "Towers"
			})
		end

		EmitterManager.manualEmit(clone)
	else
		local v = true
		local clone

		if self.Model.Name == "Chocolatier" then
			clone = ReplicatedStorage.Assets.Effects.Misc.ChocolatierSledgerSpikes:Clone()
			v = false
		else
			clone = ReplicatedStorage.Assets.Effects.Misc.SledgerIceSpikes:Clone()
		end

		clone:PivotTo(cframe)
		clone.Parent = CurrentCamera

		EasySound.Play({
			id = 140082119813309,
			parent = clone.PrimaryPart,
			playbackSpeed = 4 * random:NextNumber(0.8, 1.2),
			volume = 0.5,
			destroyOnEnd = true,
			audioGroup = "Towers"
		})

		EasySound.Play({
			id = 126908890778057,
			parent = clone.PrimaryPart,
			playbackSpeed = 4 * random:NextNumber(0.8, 1.2),
			volume = 0.5,
			destroyOnEnd = true,
			audioGroup = "Towers"
		}, 0.65)

		local count = #clone.Spikes:GetChildren()

		for i = 0, count - 1 do
			local v2 = i + 1
			local spike = clone.Spikes[v2]

			for _, child in ipairs(spike:GetChildren()) do
				local cframe2 = child.CFrame
				local size = child.Size

				child.Transparency = v and 0.35 or 0
				child.Size *= 0.5
				child.CFrame *= CFrame.new(0, -size.Y, size.Z / 2)
				local v3 = child
				TimescaleUtilities.Delay(i * 0.1, function()
					local v4 = p - p * 0.2 * (count - i)
					TweenService:Create(v3, TweenInfo.new(v4, Enum.EasingStyle.Quint), {
						CFrame = cframe2,
						Size = size
					}):Play()

					TimescaleUtilities.Wait(p + p * 0.2 * (count - i))

					local v5 = p * 0.25 * i + 0.5
					TweenService:Create(v3, TweenInfo.new(v5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						Size = v3.Size * 0,
						CFrame = v3.CFrame * CFrame.new(0, 0, size.Z * 100 / 100 / 2) - Vector3.new(0, size.Y * 100 / 100, 0),
						Transparency = 1
					}):Play()
				end)
			end
		end
	end
end

return Animator