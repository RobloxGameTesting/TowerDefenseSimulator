local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local v = Animation.new({
		Track = self.Model.Animations.Death,
		Target = self.Model.AnimationController.Animator,
		Animation = self.Model.Animations.Death,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true
	})

	self.Model.PrimaryPart.ROOT.Position = Vector3.new(0, 4.417, 0)

	self.Executables = {
		Death = function()
			local total = 0
			local heartbeatConnection = nil
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				if total >= 1 then
					heartbeatConnection:Disconnect()
					return
				end

				total += dt

				if self.Model.PrimaryPart and self.Model.PrimaryPart:FindFirstChild("ROOT") then
					self.Model.PrimaryPart.ROOT.Position = (Vector3.new(0, 4.417, 0)):Lerp(
						-Vector3.new(0, 0.583, 0),
						total
					)
				end
			end)

			v:Play()
		end
	}
end

return Animator