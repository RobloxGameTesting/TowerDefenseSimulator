local ReplicatedStorage = game:GetService("ReplicatedStorage")

local particles = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Particles")
local ParticleLODController = require(ReplicatedStorage.Client.Modules.ParticleLODController)
local BleedVisuals = {}

function BleedVisuals.onAdded(instance, _)
	local part = instance.Part or instance.PrimaryPart

	if not part then
		return nil
	end

	local bleed = particles:FindFirstChild("Bleed")

	if not bleed then
		return nil
	end

	local clone = bleed:Clone()
	clone.Parent = workspace.CurrentCamera

	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = part

	if clone:IsA("BasePart") then
		weldConstraint.Part1 = clone
		clone.CFrame = part.CFrame
	elseif clone:IsA("Model") and clone.PrimaryPart then
		weldConstraint.Part1 = clone.PrimaryPart
		clone:PivotTo(part.CFrame)
	end

	weldConstraint.Parent = clone

	return {
		effect = clone,
		root = part,
		unregisterLOD = ParticleLODController.registerRoot(clone, function()
			return part.Position
		end)
	}
end

function BleedVisuals.onUpdated(_, _, p)
	if not (p and p.effect) then
		return
	end

	local v

	if p.root then
		v = ParticleLODController.getOneShotMultiplier(p.root.Position)
	else
		v = ParticleLODController.getRootMultiplier(p.effect)
	end

	for _, emitter in p.effect:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local emitCount = emitter:GetAttribute("EmitCount")

		if not emitCount then
			continue
		end

		local scaleEmitCount = ParticleLODController.scaleEmitCount(emitCount, v)

		if scaleEmitCount > 0 then
			emitter:Emit(scaleEmitCount)
		end
	end
end

function BleedVisuals.onRemoved(_, _, p)
	if p and p.effect then
		if p.unregisterLOD then
			p.unregisterLOD()
		end

		p.effect:Destroy()
	end
end

return BleedVisuals