local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Death = function(p)
			local toxicParticles = self.Model.HumanoidRootPart.DeathEffect:Clone()
			toxicParticles.Name = "ToxicParticles"
			toxicParticles.Parent = workspace.Terrain
			toxicParticles.WorldPosition = self.Model.HumanoidRootPart.DeathEffect.WorldPosition

			for _, emitter in pairs(toxicParticles:GetChildren()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			self:Delay(p)

			for _, emitter in pairs(toxicParticles:GetChildren()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = false
				end
			end

			TimescaleUtilities.Delay(p + 3, function()
				toxicParticles:Destroy()
			end)
		end
	}
end

return Animator