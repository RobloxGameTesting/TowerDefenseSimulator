local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Model:WaitForChild("AnimationController")
	self.Model:WaitForChild("Animations")

	local v = Animation.new({
		Track = self.Model.Animations.Walk,
		Target = self.Model.AnimationController,
		Entity = self
	})

	v:Play()

	self.Executables = {
		Death = function(_)
			if self.Model.Animations:FindFirstChild("Death") then
				Animation.new({
					Track = self.Model.Animations.Death,
					Target = self.Model.AnimationController,
					Entity = self
				}):Play()
			end

			local head = self.Model:FindFirstChild("Head") or self.Model.PrimaryPart

			if head:FindFirstChild("Rattle") then
				head.Rattle:Play()
			end

			v:Stop()
		end
	}
end

return Animator