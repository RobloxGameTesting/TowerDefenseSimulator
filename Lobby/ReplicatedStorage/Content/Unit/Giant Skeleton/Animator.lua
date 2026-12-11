local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")

	self.walk = Animation.new({
		Track = animations:WaitForChild("Walk"),
		Target = animationController,
		IsPersistent = true
	})

	self.walk:Play()
	function self.DoWalk()
		self.walk:Play()
	end

	self.Executables = {
		Death = function(_)
			if self.Model.Animations:FindFirstChild("Death") then
				Animation.new({
					Track = self.Model.Animations.Death,
					Target = self.Model.AnimationController
				}):Play()
			end

			local head = self.Model:FindFirstChild("Head") or self.Model.PrimaryPart

			if head:FindFirstChild("Rattle") then
				head.Rattle:Play()
			end

			self.walk:Stop()
		end
	}
end

return Animator