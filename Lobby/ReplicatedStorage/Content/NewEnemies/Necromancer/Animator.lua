game:GetService("ReplicatedStorage")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Name = "Necromancer"

	self.Executables = {
		Attack = function(_, _)
			Animation.new({
				Track = self.Model.Animations.Summon,
				Target = self.Model.AnimationController
			}):Play()

			self:Delay(0.9)
			local summon = self.Model:FindFirstChild("Head") and self.Model.Head:FindFirstChild("Summon")

			if summon then
				summon:Play()
			end

			local humanoidRootPart = self.Model:FindFirstChild("HumanoidRootPart")
			local spawnEffect = humanoidRootPart and humanoidRootPart:FindFirstChild("SpawnEffect")

			if not spawnEffect then
				return
			end

			for _, emitter in pairs(spawnEffect:GetChildren()) do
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