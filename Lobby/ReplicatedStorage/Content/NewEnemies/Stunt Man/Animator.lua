local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local random = Random.new()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	local children = animations:WaitForChild("Spawn"):GetChildren()
	local children2 = animations:WaitForChild("Death"):GetChildren()

	Animation.new({
		Track = children[random:NextInteger(1, #children)],
		Target = animationController,
		IgnorePriority = true
	}):Play()

	local v = Animation.new({
		Track = children2[random:NextInteger(1, #children2)],
		Target = animationController,
		IgnorePriority = true
	})

	self.Executables = {
		Death = function()
			v:Play()
		end
	}
end

return Animator