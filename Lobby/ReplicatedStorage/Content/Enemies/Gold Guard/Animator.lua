local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Stab = function()
			Animation.new({
				Track = self.Model.Animations.Swing,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Slash:Play()
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
		end
	}
end

return Animator