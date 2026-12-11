local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Animator = {}
Animator.__index = Animator

local v = { "UpperTorso", "Right Arm", "Left Arm", "Head" }

function Animator:Initialize()
	self._animations = {}
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")
	local sprint = animations:WaitForChild("Sprint")
	local split = animations:WaitForChild("Split")

	self._animations.Sprint = Animation.new({ Target = animationController, Track = sprint })

	self._animations.Split = Animation.new({ Target = animationController, Track = split })

	self.Executables = {
		Decapitate = function()
			for _, v2 in ipairs(v) do
				self.Model[v2].Transparency = 1
			end

			self._animations.Split:Play()
			self._animations.Split.Controller.Ended:Once(function()
				self._animations.Sprint:Play()
			end)
		end
	}
end

return Animator