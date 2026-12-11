game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Name = "Knight"

	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart
		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
	end

	self.Executables = {
		Attack = function(p)
			Animation.new({
				Track = self.Model.Animations.Attack,
				Target = self.Model.AnimationController
			}):Play()

			local face = self.Face(p)
			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
				{ CFrame = face }
			):Play()

			self:Delay(1)
			self.Model.Head.Swing:Play()
		end
	}
end

return Animator