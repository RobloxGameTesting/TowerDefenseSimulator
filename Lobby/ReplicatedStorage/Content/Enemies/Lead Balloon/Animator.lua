local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local v = 0

	local v2 = {
		Animation.new({
			Track = self.Model.Animations.Float1,
			Target = self.Model.AnimationController
		}):Play(),
		Animation.new({
			Track = self.Model.Animations.Float2,
			Target = self.Model.AnimationController
		}),
		(Animation.new({
			Track = self.Model.Animations.Float3,
			Target = self.Model.AnimationController
		}))
	}

	local v3 = Animation.new({
		Track = self.Model.Animations.Fall,
		Target = self.Model.AnimationController
	})

	self.Executables = {
		Fall = function(duration)
			local humanoidRootPart = self.Model:FindFirstChild("HumanoidRootPart")

			v3:Play()

			local node = humanoidRootPart and humanoidRootPart:FindFirstChild("Node")

			if node then
				TweenService:Create(
					node,
					TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0),
					{
						Position = node.Position + Vector3.new(0, 2.5, 0)
					}
				):Play()
				TweenService:Create(
					humanoidRootPart,
					TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0),
					{
						CFrame = humanoidRootPart.CFrame - Vector3.new(0, 2.5, 0)
					}
				):Play()
			end

			self:Delay(duration)

			if self.PrimaryPart:FindFirstChild("Node") then
				self.PositionOffset = -self.PrimaryPart.Node.Position
				v3:Stop()
			end
		end,
		Pop = function(p, p2)
			for i = 1, math.floor(p) do
				local child = self.Model:FindFirstChild("Balloon" .. i)

				if not (child and v < i) then
					continue
				end

				v2[i]:Stop()
				child.Pop:Play()
				child.Particles:Emit(25)

				TweenService:Create(
					child,
					TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
					{
						Size = child.Size / 5,
						Transparency = 1
					}
				):Play()

				if not (#v2 <= i) then
					v2[i + 1]:Play()
				end

				child.Rope.Visible = false
				self:Delay(p2)
			end

			v = p
		end
	}
end

return Animator