local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local module = require("@self/GunnerApcSkinConfig")

local Animator = {}
Animator.__index = Animator

function Animator:_getModelConfig()
	return self.Model:FindFirstChild("Configuration")
end

function Animator:_face(p, instance)
	local primaryPart = self.Model.PrimaryPart
	local lookVector = primaryPart.CFrame.lookVector
	local unit = (p - primaryPart.Position).Unit

	local v = math.deg(math.atan2(lookVector.Z, lookVector.X) - math.atan2(unit.Z, unit.X)) * 0.017453292519943295

	if self._resetAimThread then
		task.cancel(self._resetAimThread)
		self._resetAimThread = nil
	end

	if self._resetTween then
		self._resetTween:Cancel()
		self._resetTween = nil
	end

	if not self._originalCFrame then
		self._originalCFrame = instance:IsA("Bone") and instance.CFrame or instance.C0
	end

	local v2 = self._originalCFrame * CFrame.Angles(0, v, 0)

	if instance:IsA("Bone") then
		instance.CFrame = v2
	elseif instance:IsA("Motor6D") then
		instance.C0 = v2
	end

	self._resetAimThread = self:Delay(4, function()
		if self:IsAlive() then
			local v3 = instance:IsA("Bone") and { CFrame = self._originalCFrame } or {
				C0 = self._originalCFrame
			}
			local tween = TweenService:Create(instance, TweenInfo.new(1), v3)
			tween:Play()

			self._resetTween = tween
		end
	end)
end

function Animator:_fire(instance)
	local modelConfig = self:_getModelConfig()
	local name = self.Model.Name

	local position = instance.PrimaryPart.Position
	local v

	if modelConfig then
		v = modelConfig.Y_Pivot.Value
	else
		v = self.Model.Chasis.HeadRotate
	end

	self:_face(position, v)
	local v2, v3

	if modelConfig then
		v2 = modelConfig.FireEffect.Value
		v3 = modelConfig.FireSound.Value
	else
		v2 = self.Model.Weapon.CannonBarrel.Start
		v3 = self.Model.Weapon.Head.Fire
	end

	EasySound.Play({
		name = "FireSound",
		id = v3.SoundId,
		parent = v3.Parent,
		volume = v3.Volume,
		destroyOnEnd = true,
		audioGroup = "Towers"
	})

	self.FireAnimation:Play()
	EmitterManager.manualEmit(v2)

	local v4 = module.Overrides.Bullet[name]

	if v4 then
		v4(self, v2.WorldPosition, position)
	else
		self:Bullet({ ["Start"] = v2.WorldPosition, End = position, Spread = 50, Speed = 140 })
	end

	self:Delay(self.Cooldown)
end

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")
	local primaryPart = self.Model.PrimaryPart
	local name = self.Model.Name

	local drive = primaryPart:FindFirstChild("Drive")

	if drive then
		EasySound.Play({
			id = drive.SoundId,
			parent = primaryPart,
			volume = drive.Volume,
			looped = true,
			playbackSpeed = drive.PlaybackSpeed or 1,
			audioGroup = "Towers"
		})
	end

	self.FireAnimation = Animation.new({
		Track = animations:WaitForChild("Fire"),
		Target = animationController
	})

	Animation.new({
		Track = animations:WaitForChild("Walk"),
		Target = animationController,
		IgnorePriority = true
	}):Play()

	self.Executables = {
		Death = function()
			local v = module.Overrides.DeathExplosion[name]

			if v then
				v(self)
			else
				local v2 = module.DeathExplosion[name]
				EmitterManager.Emit(v2 and v2.Name or "LargeExplosion", primaryPart.CFrame, v2 and v2.Scale or 4)
			end

			if self._resetAimThread then
				task.cancel(self._resetAimThread)
				self._resetAimThread = nil
			end

			if self._resetTween then
				self._resetTween:Cancel()
				self._resetTween = nil
			end
		end
	}

	self:Thread(function()
		local target = self:FindTarget()

		if target and self:IsAlive() then
			self:_fire(target)
		end
	end)
end

return Animator