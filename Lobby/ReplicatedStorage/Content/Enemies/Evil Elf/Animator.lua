local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Client.Controllers.Game.EffectsController)

function Animator:Initialize()
	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
	end

	self.Executables = {
		Stab = function(p)
			Animation.new({
				Track = self.Model.Animations.Attack,
				Target = self.Model.AnimationController
			}):Play()

			local face = self.Face(p)
			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(0.7, Enum.EasingStyle.Cubic, Enum.EasingDirection.In, 0, false, 0),
				{ CFrame = face }
			):Play()

			self:Delay(0.7)
			self.Model.Head.Slash:Play()
		end
	}
end

return Animator