local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")

	self._animations = {}

	self._animations.Split = Animation.new({
		Target = animationController,
		Track = animations:WaitForChild("Split")
	})

	self._animations.Walk = Animation.new({
		Target = animationController,
		Track = animations:WaitForChild("Walk")
	})

	self._animations.Split:Play()
	self._animations.Split.Controller.Ended:Once(function()
		self._animations.Walk:Play()
	end)
end

return Animator