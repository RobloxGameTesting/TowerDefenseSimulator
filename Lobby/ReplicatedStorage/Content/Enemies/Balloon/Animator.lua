local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local v = Animation.new({
		Track = self.Model.Animations.Float,
		Target = self.Model.AnimationController
	}):Play()

	local v2 = Animation.new({
		Track = self.Model.Animations.Fall,
		Target = self.Model.AnimationController
	})

	self.Executables = {
		Pop = function(duration)
			v:Stop()
			v2:Play()
			self.Model.Balloon.Pop:Play()
			self.Model.Balloon.Particles:Emit(25)

			self:Tween(
				self.Model.Balloon,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{
					Size = self.Model.Balloon.Size / 5,
					Transparency = 1
				}
			):Play()
			local humanoidRootPart = self.Model:FindFirstChild("HumanoidRootPart")

			local node = humanoidRootPart and humanoidRootPart:FindFirstChild("Node")

			if node then
				self:Tween(
					node,
					TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0),
					{
						Position = node.Position + Vector3.new(0, 2.5, 0)
					}
				):Play()
				self:Tween(
					humanoidRootPart,
					TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0),
					{
						CFrame = humanoidRootPart.CFrame - Vector3.new(0, 2.5, 0)
					}
				):Play()
			end

			self:Wait(duration)

			if self.PrimaryPart:FindFirstChild("Node") then
				self.PositionOffset = -self.PrimaryPart.Node.Position
				v2:Stop()
				self.Model.Balloon.Rope.Visible = false
				self.Model.Balloon.Transparency = 1
			end
		end
	}
end

return Animator