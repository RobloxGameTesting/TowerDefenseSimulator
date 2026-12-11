local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local clone = self.Model.DeathEffect:Clone()
	self.Executables = {
		DeathEffect = function()
			clone:PivotTo(self.Model.DeathEffect.CFrame)
			clone.Parent = workspace.Trash
			clone.Anchored = true

			for _, emitter in clone:GetDescendants() do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local emitDelay = emitter:GetAttribute("EmitDelay") or 0
				local emitCount = emitter:GetAttribute("EmitCount") or 1
				task.delay(emitDelay, function()
					emitter:Emit(emitCount)
				end)
			end

			TimescaleUtilities.CleanUp(clone, 5)
		end
	}
end

return Animator