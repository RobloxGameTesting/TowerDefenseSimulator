local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Face(p)
	local humanoidRootPart = self.Model.HumanoidRootPart

	TweenService:Create(
		humanoidRootPart,
		TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
		{
			CFrame = CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
		}
	):Play()
end

function Animator:Fire(p)
	self:Face(p)

	if self.left then
		Animation.new({
			Track = self.Model.Animations.Swing1,
			Target = self.Model.AnimationController
		}):Play()
	else
		Animation.new({
			Track = self.Model.Animations.Swing2,
			Target = self.Model.AnimationController
		}):Play()
	end

	self.Model.Head.Swing:Play()

	self.left = not self.left
end

function Animator:Initialize()
	self.left = false
	local animationController = self.Model:WaitForChild("AnimationController")

	self.guard = self.Model:WaitForChild("Guard")
	local animationController2 = self.guard:WaitForChild("AnimationController")

	self.walkAnim = animationController:LoadAnimation(self.Model.Animations.Walk)
	self.idleAnim = animationController:LoadAnimation(self.Model.Animations.Idle)

	self.guardIdle = animationController2:LoadAnimation(self.guard.Animations.Idle)

	self.walkAnim:Play()

	self.guardIdle:Play()

	local function fn() -- 2 equivalent calls inferred from this helper
		local v = self.Speed / 3.5
		self.walkAnim:AdjustSpeed(v)
	end

	fn() -- inferred equivalent call
	self.Connections:Mark(self.Replicator:GetStateChangedSignal("Speed"):Connect(function(p)
		if p == 0 then
			self.walkAnim:Stop()
			self.idleAnim:Play()
		else
			self.walkAnim:Play()
			fn() -- inferred equivalent call
			self.idleAnim:Stop()
		end
	end))

	self.Executables = {
		Death = function(_)
			self.Dead = true
		end,
		Attack = function(p)
			self:Fire(p)
		end
	}
end

return Animator