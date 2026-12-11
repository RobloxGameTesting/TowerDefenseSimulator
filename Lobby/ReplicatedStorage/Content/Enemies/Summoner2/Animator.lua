local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Name = "Necromancer Boss"

	self.Executables = {
		Attack = function(_, _)
			local v = Animation.new({
				Track = self.Model.Animations.Summon,
				Target = self.Model.AnimationController
			})

			v:Play()

			self.Model.Staff.Charm.Smoke.Enabled = true

			self:Delay(0.5)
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

			self:Delay(v.Controller.Length - 0.5)

			self.Model.Staff.Charm.Smoke.Enabled = false
		end
	}
end

return Animator