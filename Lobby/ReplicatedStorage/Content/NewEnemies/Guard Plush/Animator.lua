game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Name = "Cobalt Guard"

	self.Executables = {
		Death = function()
			local v = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v:Play()

			task.defer(function()
				while v.Controller.Length == 0 do
					self:Delay(0.01)
				end

				self:Delay(v.Controller.Length * 0.95)
				v.Controller:AdjustSpeed(0)
			end)
		end
	}
end

return Animator