local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local Animator = {}
Animator.__index = Animator

local function bulletOnStep(data)
	local alpha = data.alpha
	local lerped = data.start:Lerp(data.goal, alpha)
	local v = lerped - data.lastCFrame.Position

	return CFrame.lookAlong(lerped, v)
end

local function bulletOnFinish(p)
	p.part:Destroy()
	EmitterManager.Emit("NightshadeHit", CFrame.new(p.goal))
end

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")

	self._animations = {}

	for _, child in animations:GetChildren() do
		local v = Animation.new({
			Target = animationController,
			Track = child,
			IgnorePriority = true,
			Preload = true
		})

		self._animations[child.Name] = v
	end

	self._animations.Idle:Play()

	self:Thread(function()
		local target = self:FindTarget()

		if target then
			self:_fireAt(target)
		end
	end)
end

function Animator:_bullet(vector3: Vector3, vector3_2: Vector3)
	local v = (vector3_2 - vector3).Magnitude / 70

	local clone = ReplicatedStorage.Assets.Effects.Projectile.Biologist.NightshadeBullet:Clone()
	clone.Parent = workspace.CurrentCamera

	CustomProjectile:ThrowProjectile(vector3, vector3_2, v, clone, bulletOnStep, bulletOnFinish)
end

function Animator:_fireAt(instance)
	local position = instance.PrimaryPart.Position

	local start = self.Model.Nightshade.DEF_STEM_1.DEF_STEM_3.DEF_STEM_5.DEF_STEM_6.DEF_STEM_7.DEF_PISTIL.Start
	local worldPosition = start.WorldPosition

	self:Face(position)
	EmitterManager.manualEmit(start.Fire)
	self:_bullet(worldPosition, position)
	self._animations.Fire:Play()
	self.Model.PrimaryPart.Fire:Play()

	self:Wait(self.Replicator:Get("Cooldown"))
end

return Animator