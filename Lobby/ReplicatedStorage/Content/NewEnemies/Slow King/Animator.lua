local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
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
			local death = self.Model.Animations:FindFirstChild("Death")

			if death then
				Animation.new({ Track = death, Target = self.Model.AnimationController }):Play()
				self:Wait(4)
			end
		end
	}
end

return Animator