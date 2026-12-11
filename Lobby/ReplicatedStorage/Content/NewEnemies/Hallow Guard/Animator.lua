game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			}):Play()
		end
	}
end

return Animator