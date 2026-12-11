local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local v = Animation.new({
		Target = self.Model.AnimationController.Animator,
		Track = self.Model.Animations[`Death{math.random(1, 2)}`],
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