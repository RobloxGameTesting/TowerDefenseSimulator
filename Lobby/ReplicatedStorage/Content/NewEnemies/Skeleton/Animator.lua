local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")

	self.Executables = {
		Death = function()
			self.WalkTrack:Stop()
			Animation.new({ Track = animations.Death, Target = animationController }):Play()

			local head = self.Model:FindFirstChild("Head")

			local rattle = head and head:FindFirstChild("Rattle")

			if rattle then
				rattle:Play()
				rattle.PlaybackSpeed *= Random.new():NextNumber(0.85, 1.1)
			end
		end
	}
end

return Animator