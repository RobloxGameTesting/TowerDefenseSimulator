local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")

	self.Executables = {
		Death = function()
			self.WalkTrack:Stop()
			Animation.new({ Track = animations.Death, Target = animationController }):Play()

			local head = self.Model:FindFirstChild("Head")

			local death = head and head:FindFirstChild("Death")

			if death then
				death:Play()
				death.PlaybackSpeed *= Random.new():NextNumber(0.85, 1.1)
			end
		end
	}
end

return Animator