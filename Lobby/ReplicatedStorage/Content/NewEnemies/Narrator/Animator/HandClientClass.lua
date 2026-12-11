local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
local HandClientClass = {}
HandClientClass.__index = HandClientClass

function HandClientClass.new(clientEntity, handName: string)
	local object = setmetatable({}, HandClientClass)

	object.Maid = Maid.new()

	clientEntity.Maid:Mark(function()
		object.Maid:Sweep()
	end)

	object.clientEntity = clientEntity
	object.handName = handName
	object.handStats = clientEntity.Stats.Hands[handName]

	object.handModel = object.clientEntity.Model:WaitForChild(handName .. "Hand")
	object.handModel.Parent = workspace

	object.Replicator = TagReplicator.getReplicatorEntityFromFolder(object.clientEntity.Replicator.Folder:WaitForChild(handName .. "Hand"))

	object._animations = {}

	for _, child in object.handModel.Animations:GetChildren() do
		local v = Animation.new({
			Track = child,
			Target = object.handModel.AnimationController.Animator,
			IgnorePriority = true,
			Preload = true
		})

		object._animations[child.Name] = v
	end

	object.currentCFrame = object.handModel.PrimaryPart.CFrame
	object.currentVelocity = Vector3.new(0, 0, 0)
	object.smoothTime = 1
	object.maxSpeed = 45

	object:PlayAnimation("Walk")

	return object
end

function HandClientClass:PlayAnimation(p: string, value: number?)
	local animation = self._animations[p]

	if animation then
		animation:Play(value or 0.2)
	end

	return animation
end

function HandClientClass:StopAnimation(p: string)
	local animation = self._animations[p]

	if animation then
		animation:Stop()
	end
end

function HandClientClass:Step(p)
	local v = self.clientEntity:GetLookCFrame() * self.handStats.Offset

	local v2 = (self.handModel.Name == "LeftHand" and math.sin or math.cos)(tick() * 2) * 0.005

	local v3 = v * CFrame.new(0, v2, 0)

	local smoothDamp, currentVelocity = TweenService:SmoothDamp(
		self.currentCFrame,
		v3,
		self.currentVelocity,
		self.smoothTime,
		self.maxSpeed,
		p * GameState.TimeScale
	)
	self.currentCFrame = smoothDamp
	self.currentVelocity = currentVelocity

	if self.Replicator:Get("Moving") then
		self.handModel.PrimaryPart.CFrame = self.currentCFrame
	else
		self.currentCFrame = self.handModel.PrimaryPart.CFrame
	end
end

function HandClientClass:Destroy()
	self.handModel:Destroy()
end

return HandClientClass