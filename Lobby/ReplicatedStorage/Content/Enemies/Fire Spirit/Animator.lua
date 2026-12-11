game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

function Animator:Initialize()
	self.Executables = {
		Explode = function(p)
			local part = Instance.new("Part")
			part.Shape = "Cylinder"
			part.Size = Vector3.new(0.3, 0, 0)
			part.Anchored = true
			part.CanCollide = false
			part.Material = "Neon"
			part.Color = self.Model.Torso.Color
			part.Transparency = 0.4
			part.CFrame = CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition) * CFrame.Angles(0, 0, 1.5707963267948966)
			part.Parent = workspace.CurrentCamera

			self.Model.Head.Boom:Play()

			TweenService:Create(
				part,
				TweenInfo.new(1.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0),
				{ TweenService:Create(
						part,
						TweenInfo.new(1.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0),
						{
							Size = Vector3.new(0.3, p * 2, p * 2)
						}
					):Play() }
			):Play()

			TweenService:Create(
				part,
				TweenInfo.new(1.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0),
				{ TweenService:Create(
						part,
						TweenInfo.new(1.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0),
						{ Transparency = 1 }
					):Play() }
			):Play()

			self.Model.Torso.Fire.Enabled = false

			for _, part2 in pairs(self.Model:GetDescendants()) do
				if not part2:IsA("BasePart") then
					continue
				end

				part2.Anchored = true
				TweenService:Create(
					part2,
					TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
					{ TweenService:Create(
							part2,
							TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
							{ Transparency = 1, Size = Vector3.new(0, 0, 0) }
						):Play() }
				):Play()
			end

			TimescaleUtilities.Delay(1.25, function()
				part:Destroy()
			end)
		end
	}
end

return Animator