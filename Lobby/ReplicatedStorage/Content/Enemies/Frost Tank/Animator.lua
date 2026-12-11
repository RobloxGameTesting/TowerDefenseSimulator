local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Executables = {
		Throw = function(_, _)
			Animation.new({
				Track = self.Model.Animations.Throw,
				Target = self.Model.AnimationController
			}):Play().KeyframeReached:connect(function(p)
				local rocks = self.Model.Rocks

				if p == "Stone Appear" then
					for _, child in pairs(rocks:GetChildren()) do
						child.Transparency = 0
					end

					rocks.Main.Hit:Play()
					self.Model.HumanoidRootPart.Effect.Dirt.Enabled = true
					self:Delay(0.5)
					self.Model.HumanoidRootPart.Effect.Dirt.Enabled = false
				elseif p == "Throw" then
					for _, child in pairs(rocks:GetChildren()) do
						child.Transparency = 1
					end
				end
			end)
		end
	}
end

return Animator