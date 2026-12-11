local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local NullGuardianSounds = require(script:WaitForChild("NullGuardianSounds"))
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)

local NullGuardian = ReplicatedStorage.Assets.Effects.Mob.NullGuardian
local CorruptedPyromancer = ReplicatedStorage.Assets.Effects.Mob.CorruptedPyromancer

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model.Animations

	self.stateManager = StateManager.new()

	local NullGuardianAnimatorStates = require(script:WaitForChild("NullGuardianAnimatorStates"))
	self.stateManager:addStates(NullGuardianAnimatorStates)

	self.animations = {}
	self.sounds = {}
	self._nullAuraTowers = {}
	self._nullBubbleTowers = {}

	for _, child in animations:GetChildren() do
		local v = Animation.new({
			Track = child,
			Target = self.Model.AnimationController.Animator,
			IgnorePriority = true,
			Preload = true,
			Speed = child:GetAttribute("Speed") or nil
		})

		self.animations[child.Name] = v
	end

	self:animate("WalkAnimation")

	self.Maid:Mark(function()
		if self._nullBubbleEffect then
			self._nullBubbleEffect:Destroy()
		end
	end)

	self.Maid:Mark(function()
		self:clearTowerEffects()
		self:clearTowerEffects(true)
	end)

	local animator = self.Model.AnimationController.Animator
	self.Maid:Mark(RunService.PreAnimation:Connect(function()
		if #animator:GetPlayingAnimationTracks() == 0 then
			self:animate("WalkAnimation")
		end
	end))

	self.Executables = {
		ChangeState = function(p: string, ...)
			self.stateManager:changeState(p, self, ...)
		end,
		PathChange = function(pathName, pathDistance)
			self.PathName = pathName
			self.PathDistance = pathDistance

			self:RefreshPath(nil, nil, true)
		end,
		CastNullBubble = function(origin)
			if self._nullBubbleEffect then
				local nullBubbleEffect = self._nullBubbleEffect
				TweenService:Create(nullBubbleEffect, TweenInfo.new(2), { Transparency = 1 }):Play()
				EmitterManager.toggle(nullBubbleEffect, false)
				Debris:AddItem(nullBubbleEffect, 3)

				self._nullBubbleEffect = nil
			end

			local clone = NullGuardian.NullBubble:Clone()
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = { self.Model, workspace:WaitForChild("Towers") }
			local raycastResult = workspace:Raycast(origin, Vector3.new(0, -20, 0), raycastParams)

			if raycastResult then
				clone.CFrame = CFrame.new(raycastResult.Position + Vector3.new(0, 1.1, 0))
			else
				clone.CFrame = CFrame.new(origin - Vector3.new(0, 1, 0))
			end

			clone.Parent = workspace.CurrentCamera
			self._nullBubbleEffect = clone
			EmitterManager.toggle(clone, true)
			EasySound.Play({
				id = NullGuardianSounds.CastNullBubble,
				audioGroup = "Enemies",
				parent = self.Model.PrimaryPart,
				volume = 1,
				destroyOnEnd = true
			})

			self:Wait(0.5)
			EasySound.Play({
				id = NullGuardianSounds.NullBubbleLoop,
				audioGroup = "Enemies",
				parent = clone,
				volume = 0.5,
				looped = true
			})

			local size = clone.Size
			clone.Size = Vector3.new(0, 0, 0)
			TweenService:Create(clone, TweenInfo.new(1.5), { Size = size }):Play()
			self:Wait(1.5)
			EmitterManager.toggle(clone, false)

			for _, childName in { "PixelBorder", "BorderGlow" } do
				local emitter = clone:FindFirstChild(childName, true)

				if emitter and emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end
		end,
		CastNullBubbleModels = function(p)
			self:clearTowerEffects()
			self:addTowerEffects(p)
		end,
		NullAura = function(p)
			if not self.Model:FindFirstChild("NullAura") then
				local clone = NullGuardian.NullAura:Clone()
				clone:PivotTo(self.Model.PrimaryPart.CFrame)
				local motor6D = Instance.new("Motor6D")
				motor6D.Part0 = self.Model.PrimaryPart
				motor6D.Part1 = clone.PrimaryPart
				motor6D.C0 = CFrame.new(0, -self.Height + 1, 0) * CFrame.Angles(0, 0, 1.5707963267948966)
				motor6D.Parent = clone.PrimaryPart
				clone.Parent = self.Model
				EmitterManager.toggle(clone, true)
				EasySound.Play({
					id = NullGuardianSounds.NullAura,
					audioGroup = "Enemies",
					parent = clone.PrimaryPart,
					volume = 0.5,
					looped = true
				})
			end

			if p then
				self:clearTowerEffects(true)
				self:addTowerEffects(p, true)
			end
		end
	}
end

function Animator:clearTowerEffects(flag: boolean?)
	local v

	if flag then
		v = self._nullAuraTowers
	else
		v = self._nullBubbleTowers
	end

	for _, v2 in pairs(v) do
		local child = v2:FindFirstChild(flag and "NullAuraEffect" or "NullBubbleEffect")

		if child then
			child:Destroy()
		end
	end

	if flag then
		self._nullAuraTowers = {}
	else
		self._nullBubbleTowers = {}
	end
end

function Animator:addTowerEffects(items, flag: boolean?)
	for _, item in pairs(items) do
		local clone = CorruptedPyromancer.Burn:Clone()
		clone.Name = flag and "NullAuraEffect" or "NullBubbleEffect"
		clone.Parent = item
		clone:PivotTo(item.PrimaryPart.CFrame)
		clone.Size = item:GetExtentsSize()

		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = clone
		weldConstraint.Part1 = item.PrimaryPart
		weldConstraint.Parent = clone
	end

	if flag then
		self._nullAuraTowers = items
	else
		self._nullBubbleTowers = items
	end
end

function Animator:animate(p: string, value: number?, flag: boolean?)
	if not flag then
		for _, animation in self.animations do
			if animation.Controller.IsPlaying then
				animation:Stop()
			end
		end
	end

	local animation = self.animations[p]

	if animation then
		animation:Play(value or 0.2, 1, 1)
	end

	return animation.Controller
end

return Animator