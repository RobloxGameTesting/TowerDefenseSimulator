local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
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

function Animator:Initialize()
	self._animations = {}
	self:_setupAnimations()

	self:_playTrack("Idle", Enum.AnimationPriority.Idle)

	self:Thread(function()
		if not self:IsAlive() then
			return
		end

		local target = self:FindTarget()

		if target then
			self:_fireAt(target)
		end
	end)

	self.Executables = {
		Death = function()
			self:_playTrack("Death", Enum.AnimationPriority.Action2)
		end
	}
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

function Animator:_fireAt(instance)
	if not self:IsAlive() then
		return
	end

	local position = instance:GetPivot().Position

	self:Face(position, tweenInfo)

	local fire = self._animations.Fire

	if fire then
		fire:Stop(0)
	end

	self:_playTrack("Fire", Enum.AnimationPriority.Action)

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