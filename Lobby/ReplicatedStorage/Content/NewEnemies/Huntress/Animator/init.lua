local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

local v = { "ThrowIntro", "ThrowIdle", "Throw" }

local function setVfxInstanceEnabled(effect, enabled: boolean) -- 2 equivalent calls inferred from this helper
	if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
		effect.Enabled = enabled

		if not enabled then
			effect:Clear()
		end
	elseif effect:IsA("Beam") then
		effect.Enabled = enabled
	end
end

local function setVfxEnabled(folder, enabled: boolean) -- 6 equivalent calls inferred from this helper
	setVfxInstanceEnabled(folder, enabled) -- inferred equivalent call

	for _, descendant in folder:GetDescendants() do
		setVfxInstanceEnabled(descendant, enabled) -- inferred equivalent call
	end
end

function Animator:_disableHeldSpearVfx()
	local spearVfxTemplate = self._spearVfxTemplate

	if spearVfxTemplate and spearVfxTemplate.Parent then
		setVfxEnabled(spearVfxTemplate, false) -- inferred equivalent call
	end
end

function Animator:_stopAttackAnimations(value: number?)
	for _, v2 in v do
		self._animations[v2]:Stop(value or 0.1)
	end
end

function Animator:_suppressWalk(value: number?)
	if not self.WalkTrack then
		return
	end

	if not self.WalkTrack.IsPlaying then
		self.WalkTrack:Play(0, 0)
		self:AdjustWalkSpeed()
	end

	self.WalkTrack:AdjustWeight(0, value or 0.1)
end

function Animator:_resumeWalk(value: number?)
	if self._stateManager:getState() ~= "Walking" or self.Stopped or not self.WalkTrack then
		return
	end

	if not self.WalkTrack.IsPlaying then
		self.WalkTrack:Play(0, 0)
	end

	self:AdjustWalkSpeed()
	self.WalkTrack:AdjustWeight(1, value or 0.15)
end

function Animator:_playThrowIntro(p: number, p2: number)
	self:_stopAttackAnimations(0)

	self._animations.ThrowIdle:Play(p, p2)
	self._animations.ThrowIntro:Play(p, p2)
end

function Animator:_clearTargetHighlight()
	if self._targetHighlight then
		self._targetHighlight:Destroy()
		self._targetHighlight = nil
	end
end

function Animator:_highlightTarget(model)
	self:_clearTargetHighlight()

	if not (model and model:IsA("Model")) then
		return
	end

	local huntressTarget = Instance.new("Highlight")
	huntressTarget.Name = "HuntressTarget"
	huntressTarget.Adornee = model
	huntressTarget.FillColor = Color3.fromRGB(255, 80, 80)
	huntressTarget.OutlineColor = huntressTarget.FillColor
	huntressTarget.FillTransparency = 0.75
	huntressTarget.OutlineTransparency = 0
	huntressTarget.DepthMode = Enum.HighlightDepthMode.Occluded
	huntressTarget.Parent = model
	self._targetHighlight = huntressTarget
end

function Animator:_playSpearImpact(folder, position: Vector3)
	folder.Anchored = true
	folder.CanCollide = false
	folder.CanQuery = false
	folder.CanTouch = false
	folder.CFrame = CFrame.new(position)
	setVfxEnabled(folder, false) -- inferred equivalent call
	folder.Parent = workspace.CurrentCamera

	EmitterManager.manualEmit(folder)
	TimescaleUtilities.CleanUp(folder, 3)
end

function Animator:_fireSpear(vector3: Vector3, p: number)
	self:_disableHeldSpearVfx()

	local position = self._spearVfxTemplate.Position
	local v2 = vector3 - position

	if v2.Magnitude <= 0 then
		return
	end

	local clone = self._spearTemplate:Clone()
	local clone2 = self._spearVfxTemplate:Clone()
	local clone3 = self._impactTemplate:Clone()
	self._spearTemplate.Transparency = 1

	for _, motor6D in clone:GetDescendants() do
		if motor6D:IsA("Motor6D") then
			motor6D.Enabled = false
		end
	end

	clone.Anchored = true
	clone.CanCollide = false
	clone.CanQuery = false
	clone.CanTouch = false
	clone.Transparency = 0

	local rotation = CFrame.lookAt(Vector3.new(0, 0, 0), v2).Rotation
	clone.CFrame = CFrame.new(position) * rotation

	for _, constraint in clone2:GetDescendants() do
		if constraint:IsA("Constraint") then
			constraint.Enabled = false
		end
	end

	clone2.Anchored = false
	clone2.CanCollide = false
	clone2.CanQuery = false
	clone2.CanTouch = false
	clone2.Massless = true
	clone2.CFrame = clone.CFrame * self._spearVfxOffset
	clone2.Parent = clone

	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = clone
	weldConstraint.Part1 = clone2
	weldConstraint.Parent = clone

	clone.Parent = workspace.CurrentCamera
	setVfxEnabled(clone2, true) -- inferred equivalent call
	CustomProjectile:ThrowProjectile(position, vector3, p, clone, function(data)
		local lerped = data.start:Lerp(data.goal, data.alpha)
		return CFrame.new(lerped) * rotation
	end, function()
		self:_clearTargetHighlight()
		self:_disableHeldSpearVfx()
		self:_playSpearImpact(clone3, vector3)

		if clone.Parent then
			clone.Transparency = 1
			setVfxEnabled(clone2, false) -- inferred equivalent call
			TimescaleUtilities.CleanUp(clone, 1)
		end
	end)
end

function Animator:Initialize()
	self.Model.Animations.Walk:SetAttribute("Speed", 0.6)
	self.WalkAnimSpeed = 0.6

	self._spearTemplate = self.Model.Spear
	self._spearVfxTemplate = self.Model.SpearVFX
	self._impactTemplate = self.Model.SpearImpact
	self._spearVfxOffset = self._spearTemplate.CFrame:ToObjectSpace(self._spearVfxTemplate.CFrame)
	setVfxEnabled(self._spearVfxTemplate, false) -- inferred equivalent call
	setVfxEnabled(self._impactTemplate, false) -- inferred equivalent call
	self._stateManager = StateManager.new()
	self:LoadAnimations()

	local controller = self._animations.ThrowIntro.Controller
	controller.Priority = Enum.AnimationPriority.Action2
	controller.Looped = false

	local controller2 = self._animations.ThrowIdle.Controller
	controller2.Priority = Enum.AnimationPriority.Action
	controller2.Looped = true

	self.Maid:Mark(self._stateManager)
	self.Maid:Mark(function()
		self:_clearTargetHighlight()
		self:_disableHeldSpearVfx()
	end)
	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Stopped"):Connect(function(flag: boolean)
		if flag then
			self:_suppressWalk()
		else
			self:_resumeWalk()
		end
	end))

	local HuntressAnimatorStates = require(script:WaitForChild("HuntressAnimatorStates"))

	for _, huntressAnimatorState in HuntressAnimatorStates do
		self._stateManager:addState(huntressAnimatorState)
	end

	self.Executables = {
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, self, ...)
		end
	}

	self._stateManager:changeState("Walking", self)
end

return Animator