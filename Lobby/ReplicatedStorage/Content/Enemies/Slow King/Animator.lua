local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Model.HumanoidRootPart.Barrier.MaxVelocity = 0.025

	self.Executables = {
		Shield = function()
			TweenService:Create(
				self.Model.Barrier,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ Transparency = 1 }
			):Play()
			game.Debris:AddItem(self.Model.Barrier, 1)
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