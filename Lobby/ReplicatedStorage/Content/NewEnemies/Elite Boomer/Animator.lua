local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Explode = function(p)
			local clone = ReplicatedStorage.Assets.Effects.Particles.BoomerBile:Clone()

			clone.Parent = workspace.Terrain
			clone:ScaleTo(p)
			clone:PivotTo(self.Model.HumanoidRootPart.CFrame)

			for _, emitter in clone:GetDescendants() do
				if emitter:IsA("ParticleEmitter") then
					emitter:Emit(emitter:GetAttribute("EmitCount"))
				end
			end

			TimescaleUtilities.Delay(5, function()
				clone:Destroy()
			end)
		end
	}
end

return Animator