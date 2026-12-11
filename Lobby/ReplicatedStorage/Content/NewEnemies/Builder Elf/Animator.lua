local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
require(ReplicatedStorage.Shared.Modules.Projectile)

function Animator:Initialize()
	local v = Animation.new({
		Track = self.Model.Animations.Build,
		Target = self.Model.AnimationController,
		IsPersistent = true
	})

	self.Executables = {
		Build = function(_)
			v:Play()
		end,
		BuildStop = function()
			v:Stop()
		end
	}
end

return Animator