local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model.Animations
	local animator = self.Model.AnimationController.Animator

	local v = Animation.new({
		Track = animations.WalkAnim,
		Target = animator,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true
	})

	v:Play()

	local v2 = Animation.new({
		Track = animations.DeathAnim,
		Target = animator,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true
	})

	self.Executables = {
		Dead = function()
			v:Stop(0)
			v2:Play(0)
			self:Delay(1)
		end
	}
end

return Animator