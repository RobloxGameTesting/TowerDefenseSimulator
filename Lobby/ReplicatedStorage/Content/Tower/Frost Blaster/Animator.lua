local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)
game:GetService("Debris")

local Animator = {}
Animator.__index = Animator

local function getFireSource(object, p)
	if not object.FBXModel then
		local handle = object.Model.Weapon.Gun.Handle
		return handle, handle:FindFirstChild("Start")
	end

	local handle = object.FBXModel:FindFirstChild("Handle", true)
	local boneVFX = object.BoneVFX or object.Model:FindFirstChild("BoneVFX")
	local v

	if boneVFX then
		v = boneVFX:FindFirstChild("Handle", true) or handle
	else
		v = handle
	end

	return handle, v and v:FindFirstChild(`Start{p}`)
end

function Animator:FireVFX(p)
	local v = p + Vector3.new(0, 1.5, 0)
	local v2 = self:GetLevel() >= 4 and 4 or 0

	local fireSource, v3 = getFireSource(self, v2)

	if self.lastAnimation then
		self.lastAnimation:Stop()
	end

	self.lastAnimation = Animation.new({
		Track = self.Model.Animations.Fire[v2].Fire,
		Target = self.Model.AnimationController
	})

	self.lastAnimation:Play()

	self.AimAt(p, v)

	if v3 and fireSource then
		local fire = fireSource.Fire
		EasySound.Play({
			id = fire.SoundId,
			parent = fireSource,
			audioGroup = "Towers",
			playbackSpeed = Random.new():NextNumber(fire.PlaybackSpeed * 0.9, fire.PlaybackSpeed * 1.2),
			destroyOnEnd = true,
			volume = fire.Volume or 1
		})

		for _, emitter in pairs(v3:GetChildren()) do
			if not emitter:IsA("ParticleEmitter") then
				continue
			end

			local emitCount = emitter:GetAttribute("EmitCount") or 1

			if emitCount then
				emitter:Emit(emitCount)
			end
		end
	end
end

function Animator:Initialize()
	self.lastAnimation = nil
	self._lastRepositionServerTime = -1e999

	if self.Replicator and self.Replicator.GetStateChangedSignal then
		self.Maid:Mark(self.Replicator:GetStateChangedSignal("Position"):Connect(function()
			self._lastRepositionServerTime = workspace:GetServerTimeNow()
		end))
	end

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

	self.Executables = {
		Projectile = function(state)
			if state.Started and state.Started < self._lastRepositionServerTime then
				return
			end

			local _, v = getFireSource(self, self:GetLevel() >= 4 and 4 or 0)
			local worldPosition = v and v.WorldPosition or self.Model.PrimaryPart.Position
			local projectile

			if self.FBXModel then
				projectile = self.Model:FindFirstChild("Projectile")
			else
				projectile = self.Model:WaitForChild("Projectile")
			end

			if projectile then
				state.Projectile = projectile
				state.Decay = 1
			end

			self:FireVFX(state.End)

			state.Start = worldPosition
			Projectile:Pierce(state, function(instance, position)
				local primaryPart = instance.PrimaryPart

				if primaryPart then
					position = primaryPart.Position
				end

				if not position then
					return
				end

				EmitterManager.Emit("MagicHit", CFrame.new(position))
			end)
		end
	}
end

return Animator