local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local v = Animation.new({
		Track = self.Model.Animations.Death,
		Target = self.Model.AnimationController.Animator,
		Animation = self.Model.Animations.Death,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true
	})

	self.Executables = {
		Death = function()
			v:Play()
		end
	}
end

return Animator