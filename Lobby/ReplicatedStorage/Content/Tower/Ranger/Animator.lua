local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local function debrisAddItem(instance, lifetime) -- 3 equivalent calls inferred from this helper
	TimescaleUtilities.Delay(lifetime, function()
		instance:Destroy()
	end)
end

local function FindFirstDescendant(instance, childName)
	return instance:FindFirstChild(childName, true)
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local torso = instance:FindFirstChild("Torso") or instance:FindFirstChild("Upper Torso")
	local head = instance:FindFirstChild("Head")
	local position = torso and torso.Position or primaryPart.Position
	local v

	if head then
		v = head.Position or position
	else
		v = position
	end

	local effects = self.Model:FindFirstChild("Effects")
	local gun = self.Model.Weapon:WaitForChild("Gun")
	local v2 = self:GetLevel() > 3 and 4 or 0
	local cooldown = self.State.Cooldown

	if self.FBXModel then
		Animation.new({
			Track = self.Model.Animations.Fire[v2],
			Target = self.Model.AnimationController
		}):Play()

		self:Face(position)
		local fire = gun:FindFirstChild("Fire", true)

		if fire and fire:IsA("Sound") then
			self._fireSoundPools = self._fireSoundPools or {}
			local v3 = self._fireSoundPools[fire]

			if not v3 then
				local v4 = string.match(fire.SoundId or "", "%d+")
				local id = v4 and tonumber(v4)

				if id then
					v3 = SoundPool.new({
						id = id,
						parent = self.Model.PrimaryPart,
						volume = fire.Volume,
						size = 4
					})

					self._fireSoundPools[fire] = v3
				end
			end

			if v3 then
				v3:play({
					playbackSpeed = Random.new():NextNumber(fire.PlaybackSpeed * 0.9, fire.PlaybackSpeed * 1.2),
					volume = fire.Volume
				})
			end
		end

		local v3 = self.BoneVFX and self.BoneVFX:FindFirstChild("Start" .. tostring(self.Upgrade), true)
			or primaryPart:FindFirstChild("Start", true)
			or gun:FindFirstChild("Start", true)

		if v3 then
			self._cachedStart = v3
		end

		if not v3 and self._cachedStart then
			v3 = self._cachedStart
		end

		if v3 then
			EmitterManager.manualEmit(v3)

			local folder = effects and effects:FindFirstChild("Beam")

			if folder and folder:IsA("Folder") then
				local child = folder:FindFirstChild((tostring(self.Upgrade)))
				local start = folder:FindFirstChild("Start") or folder:FindFirstChild("0") or v3

				folder = (child or start):FindFirstChild("Attachment")
			end

			if folder then
				local lifetime = folder:GetAttribute("Lifetime") or 0.5

				local attachment = Create("Attachment", {
					Name = "End",
					Parent = workspace.Terrain,
					WorldCFrame = CFrame.new(position)
				})

				for _, child in folder:GetChildren() do
					local clone = child:Clone()
					clone.Parent = v3
					clone.Attachment0 = v3
					clone.Attachment1 = attachment
					clone.Enabled = true

					TweenService:Create(
						clone,
						TweenInfo.new(lifetime, Enum.EasingStyle.Cubic, Enum.EasingDirection.In, 0, false, 0),
						{ Width0 = 0, Width1 = 0 }
					):Play()
					debrisAddItem(clone, lifetime) -- inferred equivalent call
				end

				debrisAddItem(attachment, lifetime) -- inferred equivalent call
			else
				local weapon = self.Model:FindFirstChild("Weapon")
				local config = weapon and weapon:FindFirstChild("Config")
				local bulletType = config and config:GetAttribute("BulletType")
				self:Bullet({
					["Start"] = v3.WorldPosition,
					End = position,
					Spread = 10,
					Speed = 140,
					Bullet = bulletType or "Normal"
				})
			end
		else
			warn("No start attachment found for tower", self.Model:GetFullName())

			self:Delay(cooldown)
			return
		end
	else
		local handle = gun:WaitForChild("Handle")
		local neon = gun:FindFirstChild("Neon")

		Animation.new({
			Track = self.Model.Animations.Fire[v2].Fire,
			Target = self.Model.AnimationController
		}):Play()

		self:Face(position)
		SharedControllerFunctions.AimArmsAt(self, position)
		SharedControllerFunctions.AimHeadAt(self, v)

		local fire = handle:FindFirstChild("Fire")

		if fire and fire:IsA("Sound") then
			self._fireSoundPools = self._fireSoundPools or {}
			local v3 = self._fireSoundPools[fire]

			if not v3 then
				local v4 = string.match(fire.SoundId or "", "%d+")
				local id = v4 and tonumber(v4)

				if id then
					v3 = SoundPool.new({ id = id, parent = handle, volume = fire.Volume, size = 4 })

					self._fireSoundPools[fire] = v3
				end
			end

			if v3 then
				v3:play({
					playbackSpeed = Random.new():NextNumber(fire.PlaybackSpeed * 0.9, fire.PlaybackSpeed * 1.2),
					volume = fire.Volume
				})
			end
		end

		for _, emitter in pairs(handle.Start:GetChildren()) do
			if not emitter:IsA("ParticleEmitter") then
				continue
			end

			local emitCount = emitter:GetAttribute("EmitCount")

			if emitCount then
				emitter:Emit(emitCount)
			end
		end

		if neon then
			Laser:Lightning({
				Color = neon.Color or Color3.fromRGB(0, 170, 255),
				Start = handle.Start.WorldPosition,
				End = position,
				Lifetime = 0.5,
				Offset = Random.new():NextNumber(0.15, 0.3),
				minWidth = 0.1,
				maxWidth = 0.25,
				Bursts = 2
			})

			if neon:FindFirstChild("Shock") then
				neon.Shock.Enabled = true
				self:Delay(cooldown * 0.5, function()
					if neon and neon:FindFirstChild("Shock") then
						neon.Shock.Enabled = false
					end
				end)
			end
		else
			self:Bullet({
				["Start"] = handle.Start.WorldPosition,
				End = position,
				Spread = 10,
				Speed = 140,
				Bullet = "Normal"
			})
		end
	end

	if self.Stats.Attributes.CanExplode then
		local explosionRadiusMultiplier = self.Replicator:Get("ExplosionRadiusMultiplier") or 1

		local impactExplosion = effects and effects:FindFirstChild("ImpactExplosion")

		if impactExplosion then
			local clone = impactExplosion:Clone()
			local lifetime = clone:GetAttribute("Lifetime") or 1

			clone.CFrame = CFrame.new(position)
			clone.Parent = workspace.Terrain

			EmitterManager.manualEmit(clone)
			debrisAddItem(clone, lifetime) -- inferred equivalent call
		else
			EmitterManager.Emit(
				"ImpactExplosion",
				CFrame.new(position),
				self.Stats.Attributes.ExplosionRadius * explosionRadiusMultiplier
			)
		end
	end

	self:Delay(cooldown)
end

function Animator:Initialize()
	if not self.FBXModel then
		SharedControllerFunctions.RegisterJoints(self, {
			self.Model.Torso["Left Shoulder"],
			self.Model.Torso["Right Shoulder"]
		})
	end

	self.Maid:Mark(function()
		if self._fireSoundPools then
			for _, fireSoundPool in self._fireSoundPools do
				fireSoundPool:destroy()
			end

			self._fireSoundPools = nil
		end
	end)

	self.OnUpgrade:Connect(function()
		if self._fireSoundPools then
			for _, fireSoundPool in self._fireSoundPools do
				fireSoundPool:destroy()
			end

			for k in self._fireSoundPools do
				self._fireSoundPools[k] = nil
			end
		end
	end)

	self:Thread(function()
		local target = self:FindTarget()

		if target then
			self:Fire(target)
		end
	end)
end

return Animator