local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Executables = {
		Attack = function(_, _)
			self.Model.Head.Summon:Play()
			Animation.new({
				Track = self.Model.Animations.SpawnTroop,
				Target = self.Model.AnimationController
			}):Play()
		end
	}
end

return Animator