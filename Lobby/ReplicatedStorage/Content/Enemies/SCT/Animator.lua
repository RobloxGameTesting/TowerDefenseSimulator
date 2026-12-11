local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Executables = {
		Shoot = function()
			Animation.new({
				Track = self.Model.Animations.Shoot,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Handle.Fire:Play()
			self.Model.Handle.Start.Flash:Emit(20)
			self.Model.Handle.Start.Flash2:Emit(30)
		end
	}
end

return Animator