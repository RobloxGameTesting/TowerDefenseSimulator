local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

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

function Animator:_createBeam(worldPosition: Vector3, worldPosition2: Vector3)
	local primaryPart = self.Model.PrimaryPart
	local magnitude = (worldPosition2 - worldPosition).Magnitude

	local attachment = Create("Attachment", {
		Name = "BeamEnd",
		WorldPosition = worldPosition2,
		Parent = workspace.Terrain
	})

	local clone = primaryPart.BeamStart:Clone()

	for _, beam in clone:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment1 = attachment
		beam.Enabled = true
	end

	clone.WorldPosition = worldPosition
	clone.Parent = workspace.Terrain

	local tween = TweenService:Create(clone, TweenInfo.new(magnitude / 50), {
		WorldPosition = worldPosition2
	})

	tween:Play()
	tween.Completed:Once(function()
		clone:Destroy()
		attachment:Destroy()
	end)
end

function Animator:_fireAt(instance)
	local position = instance.PrimaryPart.Position
	local start = self.Model.Sunflower.DEF_FLOWER.Start

	self:Face(position)
	EmitterManager.manualEmit(start.Fire)
	self:_createBeam(start.WorldPosition, position)
	self._animations.Fire:Play()
	self.Model.PrimaryPart.Fire:Play()

	self:Wait(self.Replicator:Get("Cooldown"))
end

return Animator