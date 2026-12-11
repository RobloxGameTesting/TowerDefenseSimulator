local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")

	local animationController = self.Model:WaitForChild("AnimationController")

	Animation.new({
		Track = animations.Walk,
		Speed = animations.Walk:GetAttribute("Speed"),
		Target = animationController,
		IsPersistent = true,
		Entity = self,
		Properties = { Priority = Enum.AnimationPriority.Core }
	}):Play()

	self.Executables = {
		Death = function(_)
			Animation.new({
				Track = animations.Death,
				Target = animationController,
				Entity = self,
				Properties = { Priority = Enum.AnimationPriority.Action4, Looped = false }
			}):Play()
		end
	}
end

return Animator