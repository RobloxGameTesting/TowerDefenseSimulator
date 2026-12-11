local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	local dash = self.Model:WaitForChild("HumanoidRootPart"):WaitForChild("Dash")
	dash.Enabled = true

	local spawn = self.Model:WaitForChild("Head"):WaitForChild("Spawn")

	if spawn then
		spawn:Play()
	end

	self.Executables = {
		Death = function()
			local v = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v:Play()

			local death = self.Model:WaitForChild("Head"):WaitForChild("Death")

			if death then
				death:Play()
			end

			local dash = self.Model:WaitForChild("HumanoidRootPart"):WaitForChild("Dash")
			dash.Enabled = false

			task.defer(function()
				while v.Controller.Length == 0 do
					task.wait()
				end

				task.wait(v.Controller.Length * 0.95)
				v.Controller:AdjustSpeed(0)
			end)
		end
	}
end

return Animator