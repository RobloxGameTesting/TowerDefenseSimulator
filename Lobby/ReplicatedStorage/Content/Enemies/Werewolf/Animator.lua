local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local v = Animation.new({
		Track = self.Model.Animations.Run,
		Target = self.Model.AnimationController
	})

	local v2 = Animation.new({
		Track = self.Model.Animations.Walk,
		Target = self.Model.AnimationController
	})

	v2:Play()

	self.Executables = {
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()

			self.Model.Head.Died.PlaybackSpeed = 1 * GameState.TimeScale

			self.Model.Head.Died:Play()
		end,
		Charge = function(p)
			v2:Stop()

			v:Play()

			self.Model.Head.Charge:Play()

			self:Delay(p)

			v:Stop()

			v2:Play()
		end
	}
end

return Animator