local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Bezier = require(ReplicatedStorage.Shared.Modules.Bezier)
local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Sounds = require(script.Sounds)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local cframe = CFrame.Angles(0, 1.5707963267948966, 0)

local v = {
	Equip_Idle = Enum.AnimationPriority.Idle,
	Equip = Enum.AnimationPriority.Action,
	Unequip = Enum.AnimationPriority.Action,
	Draw = Enum.AnimationPriority.Action,
	Fire = Enum.AnimationPriority.Action,
	Death = Enum.AnimationPriority.Action4
}

local Animator = {}
Animator.__index = Animator

local function playSound(name: string, parent) -- 2 equivalent calls inferred from this helper
	local sound = Sounds[name]
	EasySound.Play({
		id = sound.SoundId,
		volume = sound.Volume,
		emitter = sound.Emitter,
		name = name,
		parent = parent,
		destroyOnEnd = true,
		soundGroupName = "Enemies"
	})
end

local function prepareEffect(clone) -- 1 equivalent call inferred from this helper
	clone.Anchored = true
	clone.CanCollide = false
	clone.CanQuery = false
	clone.CanTouch = false
	clone.CastShadow = false
	clone.Transparency = 1
end

function Animator:_playAnimation(p: string, p2: number?)
	local animation = self._animations[p]
	local v2 = animation:Play(0)

	if p2 and p2 > 0 and v2 and v2.Length > 0 then
		animation:ScaleAnimationToTime(p2)
	end
end

function Animator:_createArrow()
	local artemisArrow = self.Model.Arrow:Clone()

	for _, motor6D in artemisArrow:GetDescendants() do
		if motor6D:IsA("Motor6D") then
			motor6D:Destroy()
		end
	end

	artemisArrow.Name = "ArtemisArrow"
	artemisArrow.Anchored = true
	artemisArrow.Massless = true
	artemisArrow.CanCollide = false
	artemisArrow.CanTouch = false
	artemisArrow.CanQuery = false
	artemisArrow.CastShadow = false
	artemisArrow.Transparency = 0
	artemisArrow.LocalTransparencyModifier = 0
	return artemisArrow
end

function Animator:_fireArrow(vector3: Vector3, p: number)
	local worldPosition = self.Model.FireAtt.Value.WorldPosition

	local v2 = workspace.Gravity * p ^ 2 / 8
	local v3 = worldPosition:Lerp(vector3, 0.5) + Vector3.new(0, 1, 0) * v2 * 2
	local v4 = Bezier.new(worldPosition, v3, vector3)

	local arrow = self:_createArrow()
	arrow.CFrame = CFrame.lookAt(worldPosition, v3)
	arrow.Parent = workspace.Trash
	local clone

	if self._arrowVfxTemplate then
		clone = self._arrowVfxTemplate:Clone()
	else
		clone = nil
	end

	if clone then
		prepareEffect(clone) -- inferred equivalent call
		clone.CFrame = arrow.CFrame * cframe
		clone.Parent = arrow
		EmitterManager.manualEmit(clone, "ParticleEmitter")
	end

	local maid = self.Maid
	maid:Mark(arrow)
	CustomProjectile:ThrowProjectile(worldPosition, vector3, p, arrow, function(p2)
		if not arrow.Parent then
			return nil
		end

		local alpha = p2.alpha
		local v5 = v4:Get(alpha)
		local v6 = (v3 - worldPosition) * (1 - alpha) + (vector3 - v3) * alpha
		local cframe2

		if v6.Magnitude > 0 then
			cframe2 = CFrame.lookAt(v5, v5 + v6)
		else
			cframe2 = CFrame.new(v5)
		end

		if clone then
			clone.CFrame = cframe2 * cframe
		end

		return cframe2
	end, function()
		maid:Unmark(arrow)

		if not arrow.Parent then
			return
		end

		if not clone then
			arrow:Destroy()

			return
		end

		arrow.Transparency = 1
		EmitterManager.toggle(clone, false)
		TimescaleUtilities.CleanUp(arrow, 1)
	end)
end

function Animator:Initialize()
	local arrowVFX = self.Model:FindFirstChild("ArrowVFX")

	if arrowVFX then
		arrowVFX.Parent = nil
		self.Maid:Mark(arrowVFX)
		self._arrowVfxTemplate = arrowVFX
	end

	self._animations = {}

	for _, animation in self.Model.Animations:GetChildren() do
		if not (animation:IsA("Animation") and animation.Name ~= "Walk") then
			continue
		end

		local name = animation.Name
		self._animations[name] = Animation.new({
			Track = animation,
			Target = self.AnimationAnimator,
			Entity = self,
			Preload = true,
			IgnorePriority = name == "Equip_Idle",
			Properties = {
				Looped = name == "Equip_Idle",
				Priority = v[name]
			}
		})
	end

	self.Executables = {
		Equip = function(p)
			if self._dead then
				return
			end

			self.Model.Arrow.Transparency = 0
			self:_playAnimation("Equip", p)
		end,
		Draw = function(p, duration)
			if self._dead then
				return
			end

			self:_playAnimation("Equip_Idle")
			self.Model.Arrow.Transparency = 0
			self:Face(p, TweenInfo.new(duration))
			self:_playAnimation("Draw", duration)
			playSound("ArrowDraw", self.Model.FireAtt.Value) -- inferred equivalent call
		end,
		Fire = function(p, p2, p3)
			if self._dead then
				return
			end

			self:_playAnimation("Fire", p3)
			playSound("ArrowFire", self.Model.FireAtt.Value) -- inferred equivalent call
			self:_fireArrow(p, p2)
			self.Model.Arrow.Transparency = 1
		end,
		Unequip = function(p)
			if self._dead then
				return
			end

			if self._animations.Equip_Idle then
				self._animations.Equip_Idle:Stop(0.1)
			end

			self.Model.Arrow.Transparency = 0
			self:_playAnimation("Unequip", p)
		end,
		Death = function()
			if self._dead then
				return
			end

			self._dead = true
			self.Model.Arrow.Transparency = 0

			if self._animations.Equip_Idle then
				self._animations.Equip_Idle:Stop(0.1)
			end

			self:_playAnimation("Death")
		end
	}
end

return Animator