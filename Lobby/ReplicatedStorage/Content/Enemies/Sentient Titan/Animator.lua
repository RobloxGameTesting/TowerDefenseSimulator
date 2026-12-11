local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Stab = function()
			Animation.new({
				Track = self.Model.Animations.Smash,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Scream.PlaybackSpeed = 1 * GameState.TimeScale
			self.Model.Head.Scream:Play()

			self:Delay(0.75)

			self.Model.HumanoidRootPart.Effects.Impact:Emit(1)
			self.Model.HumanoidRootPart.Effects.Stomp.PlaybackSpeed = 1 * GameState.TimeScale
			self.Model.HumanoidRootPart.Effects.Stomp:Play()
		end
	}
end

return Animator