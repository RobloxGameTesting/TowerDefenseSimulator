local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local Animator = {}
Animator.__index = Animator

local random = Random.new()

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local torso = instance:FindFirstChild("Torso")
	local head = instance:FindFirstChild("Head")
	local position = torso and torso.Position or primaryPart.Position
	local v

	if head then
		v = head.Position or position
	else
		v = position
	end

	self.AimAt(position, v)

	if self.lastAnimation then
		self.lastAnimation:Stop()
	end

	self.fireAnimation:Play()
	self.lastAnimation = self.fireAnimation

	local v2 = nil
	local sound = nil
	local bullet = nil
	local color = BrickColor.new("Toothpaste").Color

	if self.FBXModel then
		local configuration = self.Model.Weapon:FindFirstChild("Configuration", true)

		if configuration then
			v2 = configuration.Attachments.Start.Value
			sound = configuration.Sounds.Fire.Value
			bullet = configuration:GetAttribute("BulletType")

			local randomBullets = configuration:FindFirstChild("RandomBullets")

			if randomBullets and #randomBullets:GetChildren() > 0 then
				local children = randomBullets:GetChildren()
				bullet = children[random:NextInteger(1, #children)].Name
				color = nil
			end
		end
	else
		local handle = self.Model.Weapon.Gun.Handle
		v2 = handle.Start
		sound = handle:FindFirstChild("Fire")
	end

	if sound and sound:IsA("Sound") then
		local v3 = string.match(sound.SoundId or "", "%d+")
		local id = v3 and tonumber(v3)

		if id then
			EasySound.Play({
				id = id,
				parent = sound.Parent,
				volume = sound.Volume,
				playbackSpeed = random:NextNumber(sound.PlaybackSpeed * 0.9, sound.PlaybackSpeed * 1.2),
				soundGroupName = "Towers",
				destroyOnEnd = true
			})
		end
	end

	self:Bullet({
		["Start"] = v2.WorldPosition,
		End = position,
		Spread = 50,
		Speed = 140,
		Color = color,
		Bullet = bullet
	})

	EmitterManager.manualEmit(v2)

	self:Delay(self.State.Cooldown)
end

function Animator:ToggleModel(instance, p)
	for _, part in pairs(instance:GetChildren()) do
		if part:IsA("BasePart") then
			part.Transparency = p and 0 or 1
		end
	end
end

function Animator:Initialize()
	self.throwing = false
	self.reloading = false
	self.lastAnimation = nil
	self.fireAnimation = nil

	local function updateAnimations(p: number) -- 2 equivalent calls inferred from this helper
		self.fireAnimation = Animation.new({
			Track = self.Model.Animations.Fire[p].Fire,
			Target = self.Model.AnimationController
		})
	end

	updateAnimations(0) -- inferred equivalent call
	self.OnUpgrade:Connect(function(p: number)
		if p == 3 then
			updateAnimations(3) -- inferred equivalent call
		end
	end)

	if not self.FBXModel then
		SharedControllerFunctions.RegisterJoints(self, {
			self.Model.Torso["Left Shoulder"],
			self.Model.Torso["Right Shoulder"]
		})
	end

	function self.AimAt(p, p2)
		self:Face(p)
		SharedControllerFunctions.AimArmsAt(self, p)
		SharedControllerFunctions.AimHeadAt(self, p2 or p)
	end

	self:Thread(function()
		local target = self:FindTarget()

		if target and not (self.reloading or self.throwing) then
			self:Fire(target)
		end
	end)

	self.Executables = {
		Reloading = function(reloading: boolean)
			self.reloading = reloading
		end,
		Grenade = function(data, p)
			self.throwing = true
			local grenade = self.Model.Grenade
			local v = workspace:GetServerTimeNow() - p

			self:ToggleModel(grenade, true)

			if self.lastAnimation then
				self.lastAnimation:Stop()
			end

			self.lastAnimation = Animation.new({
				Track = self.Model.Animations.Grenade,
				Target = self.Model.AnimationController
			})

			self.lastAnimation:Play()

			task.spawn(function()
				task.wait((math.clamp(self.Stats.Attributes.GrenadeEquip - v, 0, self.Stats.Attributes.GrenadeEquip)))

				self.AimAt(data.goal)
				local sound = grenade.Grenade:FindFirstChild("Fire")
				local value = nil

				if not sound and self.FBXModel then
					local configuration = self.Model.Grenade:FindFirstChild("Configuration", true)

					if configuration then
						sound = configuration.Sounds.Fire.Value
						local explosion = configuration:FindFirstChild("Explosion")

						if explosion and explosion:IsA("ObjectValue") then
							value = explosion.Value
						end
					end
				end

				if sound and sound:IsA("Sound") then
					local v2 = string.match(sound.SoundId or "", "%d+")
					local id = v2 and tonumber(v2)

					if id then
						EasySound.Play({
							id = id,
							parent = grenade.Grenade,
							volume = sound.Volume,
							soundGroupName = "Towers",
							destroyOnEnd = true
						})
					end
				end

				local clone = grenade:Clone()
				clone.Parent = workspace.CurrentCamera

				if self.FBXModel then
					for _, motor6D in clone:GetDescendants() do
						if motor6D:IsA("Motor6D") then
							motor6D:Destroy()
						end
					end
				end

				self:ToggleModel(grenade, false)
				self:ToggleModel(clone, true)

				local number = random:NextNumber()

				ItemDrop.Drop(
					data.start,
					data.goal,
					clone,
					data.dtMultiplier,
					data.gravity,
					data.velocity,
					function(p2, p3, p4)
						local v2 = CFrame.lookAt(p3, p4) * CFrame.Angles(number + p2, number + p2, 0)
						return v2 - v2.Position
					end
				):andThen(function()
					clone:Destroy()

					if not value then
						EmitterManager.Emit(
							"IceExplosion",
							CFrame.new(data.goal),
							self.Stats.Attributes.ExplosionRadius
						)

						return
					end

					local clone2 = value:Clone()
					clone2.Position = data.goal
					clone2.Parent = workspace
					clone2.Anchored = true
					EmitterManager.manualEmit(clone2)
					EasySound.Play({
						id = 6635977730,
						parent = clone2,
						audioGroup = "Towers",
						destroyOnEnd = true,
						volume = 0.5
					})

					game.Debris:AddItem(clone2, 2)
				end)
			end)

			self:Delay(1.5)

			self.throwing = false
		end
	}
end

return Animator