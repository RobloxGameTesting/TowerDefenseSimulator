game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

function Animator:Initialize()
	self.Executables = {
		Stomp = function(duration, p)
			local clone = ReplicatedStorage.Assets.Effects.Mob.SonicBoom:Clone()
			clone.CFrame = CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition)
			clone.Orientation = Vector3.new(90, -90, 0)
			clone.BrickColor = BrickColor.new("Black")

			Animation.new({
				Track = self.Model.Animations.Stomp,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.75)
			self.Model.Head.Stomp:Play()

			clone.Parent = workspace.CurrentCamera
			local vector3 = Vector3.new(p * duration, p * duration, 0.1)
			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = vector3, Transparency = 1 }
			):Play()

			TimescaleUtilities.Delay(duration, function()
				clone:Destroy()
			end)
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Dead:Play()
		end
	}
end

return Animator