local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	local track = self.Model.AnimationController:LoadAnimation(self.Model.Animations.Run)
	track.Priority = Enum.AnimationPriority.Action
	track:Play()

	track:AdjustSpeed(2)

	self.Executables = {
		Normal = function()
			self.Model.Riot:Destroy()
			self.Model.Head.Break:Play()
			track:Stop()
		end
	}
end

return Animator