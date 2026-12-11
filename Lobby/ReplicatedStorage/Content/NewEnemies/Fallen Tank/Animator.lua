local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Animator = {}

Animator.__index = Animator

function Animator:Initialize()
	local v = Animation.new({
		Track = self.Model.Animations.Death,
		Target = self.Model.AnimationController,
		Preload = true
	})

	self.Executables = {
		Death = function()
			self.WalkTrack:Stop()
			v:Play(0)
		end
	}
end

return Animator