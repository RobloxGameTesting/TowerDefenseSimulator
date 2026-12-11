local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Name = "Necromancer"

	self.Executables = {
		Attack = function(_, _)
			Animation.new({
				Track = self.Model.Animations.Summon,
				Target = self.Model.AnimationController
			}):Play()

			self:Delay(0.9)
			self.Model.Head.Summon:Play()

			for _, emitter in pairs(self.Model.HumanoidRootPart.SpawnEffect:GetChildren()) do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local emitCount = emitter:GetAttribute("EmitCount")

				if emitCount then
					emitter:Emit(emitCount)
				end
			end
		end
	}
end

return Animator