local ReplicatedStorage = game:GetService("ReplicatedStorage")

local particles = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Particles")
local ParticleLODController = require(ReplicatedStorage.Client.Modules.ParticleLODController)
local PoisonVisuals = {}

function PoisonVisuals.onAdded(instance, _)
	local part = instance.Part or instance.PrimaryPart

	if not part then
		return nil
	end

	local poisonEffecct = particles:FindFirstChild("PoisonEffecct")

	if not poisonEffecct then
		return nil
	end

	local emitter = poisonEffecct:FindFirstChild("Emitter")

	if not emitter then
		return nil
	end

	local clones = {}
	local oneShotMultiplier = ParticleLODController.getOneShotMultiplier(part.Position)

	local shadow = emitter:FindFirstChild("Shadow")

	if shadow then
		local clone = shadow:Clone()
		clone.Parent = part
		local scaleEmitCount = ParticleLODController.scaleEmitCount(5, oneShotMultiplier)

		if scaleEmitCount > 0 then
			clone:Emit(scaleEmitCount)
		end

		table.insert(clones, clone)
	end

	local arrows = emitter:FindFirstChild("Arrows")

	if arrows then
		local clone = arrows:Clone()
		clone.Parent = part
		local scaleEmitCount = ParticleLODController.scaleEmitCount(2, oneShotMultiplier)

		if scaleEmitCount > 0 then
			clone:Emit(scaleEmitCount)
		end

		table.insert(clones, clone)
	end

	return { particles = clones }
end

function PoisonVisuals.onRemoved(_, _, p)
	if not (p and p.particles) then
		return
	end

	for _, particle in p.particles do
		particle.Enabled = false
		task.delay(particle.Lifetime.Max, function()
			particle:Destroy()
		end)
	end
end

return PoisonVisuals