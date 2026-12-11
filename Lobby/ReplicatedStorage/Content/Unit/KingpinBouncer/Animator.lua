local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)

local tweenInfo = TweenInfo.new(0.15)

local Animator = {}
Animator.__index = Animator

local function playUnitSound(model, id: number) -- 1 equivalent call inferred from this helper
	EasySound.Play({
		id = id,
		parent = model.PrimaryPart,
		position = model:GetPivot().Position,
		destroyOnEnd = true,
		audioGroup = "Towers",
		timeScaled = true
	})
end

function Animator:Initialize()
	self._animations = {}
	self._attack = 0
	self._lastAttacked = nil
	self._lastSwingTrack = nil
	self:_setupAnimations()

	self:_playTrack("Walk", Enum.AnimationPriority.Core)

	task.spawn(function()
		self:_setStandby((self.Replicator:WaitForState("Standby")))
	end)

	self.Replicator:GetStateChangedSignal("Standby"):Connect(function(flag: boolean)
		self:_setStandby(flag)
	end)

	self:Thread(function()
		if not self:IsAlive() then
			return
		end

		local target = self:FindTarget()

		if target and self:_canFire() then
			self:_fireAt(target)
		end
	end)

	self.Executables = {
		Death = function()
			self:_setStandby(false)
			self:_playTrack("Death", Enum.AnimationPriority.Action2)
		end
	}
end

function Animator:_canFire()
	return self:IsAlive() and self.Replicator:Get("Standby") == true
end

function Animator:_setupAnimations()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	for _, animation in animations:GetChildren() do
		if animation:IsA("Animation") then
			self._animations[animation.Name] = Animation.new({
				Track = animation,
				Target = animationController,
				IsPersistent = true,
				Entity = { TimeScaled = true }
			})
		end
	end
end

function Animator:_playTrack(p: string, priority)
	local animation = self._animations[p]

	if not animation then
		return nil
	end

	local v = animation:Play()

	if priority then
		v.Priority = priority
	end

	return v
end

function Animator:_stopTrack(p: string)
	local animation = self._animations[p]

	if animation then
		animation:Stop()
	end
end

function Animator:_setStandby(flag: boolean)
	if flag then
		self:_playTrack("Idle", Enum.AnimationPriority.Idle)
		return
	end

	self:_stopTrack("Idle")
	self._attack = 0
end

function Animator:_fireAt(instance)
	if not self:IsAlive() then
		return
	end

	self:Face(instance:GetPivot().Position, tweenInfo)

	local cooldown = self.Replicator:Get("Cooldown") or self.Stats.Cooldown

	local time = ServerTicks.getTime()

	local attack = not (self._lastAttacked and time - self._lastAttacked < cooldown + 0.1) and 1 or self._attack % 2 + 1

	local formatted = `Attack{attack}`

	if self._lastSwingTrack then
		self._lastSwingTrack:Stop()
	end

	self._lastSwingTrack = self:_playTrack(formatted, Enum.AnimationPriority.Action)
	playUnitSound(self.Model, 82126891885889) -- inferred equivalent call
	self._attack = attack
	self._lastAttacked = time

	self:Wait(cooldown)
end

return Animator