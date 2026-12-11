local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Executables = {
		Revive = function()
			Animation.new({
				Track = self.Model.Animations.Revive,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Revive:Play()

			self:Delay(2.3)
			self.Model.Head.Blood:Play()
			self.Model.Head.Bits:Emit(40)
			self.Model.Head.Effect.Blood.Enabled = true
			self.Model.Head1.Transparency = 1
			self.Model.Spot.Transparency = 0

			self:Delay(0.5)

			for _, descendant in pairs(self.Model:GetDescendants()) do
				if descendant:IsA("ParticleEmitter") and descendant.Name == "Rage" then
					descendant.Enabled = true
				elseif descendant:IsA("BasePart") and descendant.Name == "Vein" then
					TweenService:Create(
						descendant,
						TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
						{ Transparency = 0 }
					):Play()
				end
			end

			self.Name = "Reanimated"
		end
	}
end

return Animator