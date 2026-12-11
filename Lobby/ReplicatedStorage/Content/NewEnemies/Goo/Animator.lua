local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Explode = function(radius)
			EffectsController.Explosion({
				["Position"] = self.Model.HumanoidRootPart.Position,
				Radius = radius,
				Color = BrickColor.new("Shamrock"),
				Sound = 3781479909,
				Material = Enum.Material.Neon,
				Particles = false,
				Visible = true,
				Type = "Sphere"
			})

			local toxicParticles = self.Model.HumanoidRootPart.DeathParticle:Clone()
			toxicParticles.Name = "ToxicParticles"
			toxicParticles.Parent = workspace.Terrain
			toxicParticles.WorldPosition = self.Model.HumanoidRootPart.DeathParticle.WorldPosition

			for _, emitter in pairs(toxicParticles:GetChildren()) do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local emitCount = emitter:GetAttribute("EmitCount")

				if emitCount then
					emitter:Emit(emitCount)
				end
			end

			TimescaleUtilities.Delay(2, function()
				toxicParticles:Destroy()
			end)
		end
	}
end

return Animator