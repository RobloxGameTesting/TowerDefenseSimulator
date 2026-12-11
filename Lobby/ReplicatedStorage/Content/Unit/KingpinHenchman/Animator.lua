local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local tweenInfo = TweenInfo.new(0.3)

local Animator = {}
Animator.__index = Animator

local function resolveWeaponConfig(instance) -- 1 equivalent call inferred from this helper
	local weapon = instance:FindFirstChild("Weapon")

	if not weapon then
		return
	end

	local gun = weapon:FindFirstChild("Gun")

	if gun then
		return gun:FindFirstChildOfClass("Configuration")
	end
end

local function resolveAttachment(model, childName: string) -- 1 equivalent call inferred from this helper
	local weaponConfig = resolveWeaponConfig(model) -- inferred equivalent call

	if not weaponConfig then
		return
	end

	local attachments = weaponConfig:FindFirstChild("Attachments")

	if not attachments then
		return
	end

	local child = attachments:FindFirstChild(childName)

	if child then
		return child.Value
	end
end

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

function Animator:_stopTrack(p: string, p2: number?)
	local animation = self._animations[p]

	if animation then
		animation:Stop(p2)
	end
end

function Animator:_setStandby(flag: boolean)
	if flag then
		self:_playTrack("Idle", Enum.AnimationPriority.Idle)
		return
	end

	self:_stopTrack("Idle")
	self:_stopTrack("Fire")
end

function Animator:_fireAt(instance)
	if not self:IsAlive() then
		return
	end

	local position = instance:GetPivot().Position

	self:Face(position, tweenInfo)

	self:_stopTrack("Fire", 0)
	self:_playTrack("Fire", Enum.AnimationPriority.Action)
	playUnitSound(self.Model, 116135516334256) -- inferred equivalent call

	local attachment = resolveAttachment(self.Model, "Start") -- inferred equivalent call

	if attachment then
		self:Bullet({
			Start = attachment.WorldPosition,
			End = position,
			Spread = 50,
			Speed = 140,
			Color = self.Model:GetAttribute("BulletColor")
		})

		EmitterManager.manualEmit(attachment)
	end

	self:Wait(self.Replicator:Get("Cooldown"))
end

return Animator