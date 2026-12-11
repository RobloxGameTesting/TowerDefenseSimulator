local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Name = "Circuit"

	self.Executables = {
		Lightning = function(p, p2)
			local vector3 = Vector3.new(0, Random.new():NextNumber(5, 8), 0)

			Laser:Bolt({
				["Start"] = p.HumanoidRootPart.Position + vector3,
				Pos = p.HumanoidRootPart.Position,
				Color = BrickColor.new("Medium blue"),
				Transparency = 0.1,
				Size = 0.15,
				Fade = 2,
				Type = "Fade"
			})

			local speedEffect = self.Model.HumanoidRootPart.SpeedEffect

			for _, emitter in pairs(speedEffect:GetChildren()) do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local clone = emitter:Clone()
				clone.Parent = p.Hitbox
				clone.Enabled = true
				TimescaleUtilities.Delay(p2, function()
					clone:Destroy()
				end)
			end
		end
	}
end

return Animator