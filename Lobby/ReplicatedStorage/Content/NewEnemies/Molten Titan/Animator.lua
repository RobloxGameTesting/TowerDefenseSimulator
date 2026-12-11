local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._deathAnimation = Animation.new({
		Track = animations:WaitForChild("Death"),
		Target = animationController
	})

	self.Maid:Mark(self._deathAnimation)

	self.Executables = {
		Death = function()
			self._deathAnimation:Play()
		end
	}
end

return Animator