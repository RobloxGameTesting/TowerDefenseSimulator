local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local buffs = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Buffs")
local ParticleLODController = require(ReplicatedStorage.Client.Modules.ParticleLODController)

local function log(...)
	if RunService:IsStudio() then
		warn("[NeuralyzedVisuals]", ...)
	end
end

local function validateTemplate(model)
	if not model:IsA("Model") then
		return false, `template must be a Model, got {model.ClassName}`
	end

	local part = model:FindFirstChild("Part")

	if not (part and part:IsA("BasePart")) then
		return false, "missing direct child BasePart named \"Part\""
	end

	local weldConstraint = part:FindFirstChild("WeldConstraint")

	if weldConstraint and weldConstraint:IsA("WeldConstraint") then
		return true, nil
	end

	return false, "Part missing \"WeldConstraint\""
end

local function getEnemyHeightMetric(instance, instance2)
	local hitbox = instance:FindFirstChild("Hitbox")

	if hitbox and hitbox:IsA("BasePart") then
		return hitbox.Size.Y
	end

	local node = instance2:FindFirstChild("Node")

	if node and node:IsA("Attachment") then
		return (math.abs(node.Position.Y))
	end

	return (math.max(instance2.Size.Y * 0.5, 2))
end

local function getScaleRatio(model, primaryPart)
	local hitbox = model:FindFirstChild("Hitbox")

	if hitbox and hitbox:IsA("BasePart") then
		return hitbox.Size.Y / 2.5
	end

	local node = primaryPart:FindFirstChild("Node")

	if node and node:IsA("Attachment") then
		return math.abs(node.Position.Y) / 2
	end

	return getEnemyHeightMetric(model, primaryPart) / 2
end

local function getFloorOffsetY(model, primaryPart)
	local hitbox = model:FindFirstChild("Hitbox")

	if hitbox and hitbox:IsA("BasePart") then
		return hitbox.Size.Y * 0.5
	end

	local node = primaryPart:FindFirstChild("Node")

	if node and node:IsA("Attachment") then
		return (math.abs(node.Position.Y))
	end

	return (math.max(primaryPart.Size.Y * 0.5, 2))
end

local function emitBigPuffOnce(result, p: number)
	local part = result:FindFirstChild("Part")

	if not (part and part:IsA("BasePart")) then
		return
	end

	local bigPuff = part:FindFirstChild("BigPuff")

	if not (bigPuff and bigPuff:IsA("ParticleEmitter")) then
		return
	end

	bigPuff.Enabled = true

	local scaleEmitCount = ParticleLODController.scaleEmitCount(1, p)

	if scaleEmitCount > 0 then
		bigPuff:Emit(scaleEmitCount)
	end
end

local NeuralyzedVisuals = {}

function NeuralyzedVisuals.onAdded(p, _)
	local model = p.Model

	if not model then
		return nil
	end

	local primaryPart = model.PrimaryPart

	if not primaryPart then
		log("Enemy has no PrimaryPart:", model:GetFullName())
		return nil
	end

	local neuralyzed = buffs:FindFirstChild("Neuralyzed")

	if not neuralyzed then
		log("No Neuralyzed template at Assets.Effects.Buffs.Neuralyzed — place your Model there")

		return nil
	end

	local v, v2 = validateTemplate(neuralyzed)

	if not v then
		log("Invalid Neuralyzed VFX template:", v2)
		return nil
	end

	local success, result = pcall(function()
		local clone = neuralyzed:Clone()
		clone:ScaleTo(1)
		clone:ScaleTo((math.clamp(getScaleRatio(model, primaryPart), 0.25, 6)))
		clone:PivotTo(model:GetPivot())

		local part = clone:FindFirstChild("Part")

		if not (part and part:IsA("BasePart")) then
			error("Neuralyzed clone missing Part BasePart")
		end

		local floorAttachment = part:FindFirstChild("FloorAttachment")

		if floorAttachment and floorAttachment:IsA("Attachment") then
			floorAttachment.Position = Vector3.new(0, -getFloorOffsetY(model, primaryPart), 0)
		end

		local weldConstraint = part:FindFirstChildOfClass("WeldConstraint")

		if weldConstraint then
			weldConstraint.Part0 = part
			weldConstraint.Part1 = primaryPart
		end

		clone.Parent = workspace.CurrentCamera
		return clone
	end)

	if not success then
		log("Failed to setup Neuralyzed VFX:", result)
		return nil
	end

	local root = ParticleLODController.registerRoot(result, function()
		return primaryPart.Position
	end)

	emitBigPuffOnce(result, ParticleLODController.getOneShotMultiplier(primaryPart.Position))

	local connection = nil

	if p.Replicator then
		connection = p.Replicator:GetStateChangedSignal("Health"):Connect(function(p2)
			if p2 <= 0 then
				result:Destroy()

				if connection then
					connection:Disconnect()
					connection = nil
				end
			end
		end)
	end

	return { model = result, healthConn = connection, unregisterLOD = root }
end

function NeuralyzedVisuals.onRemoved(_, _, data)
	if not data then
		return
	end

	if data.model then
		if data.unregisterLOD then
			data.unregisterLOD()
		end

		data.model:Destroy()
	end

	if data.healthConn then
		data.healthConn:Disconnect()
	end
end

return NeuralyzedVisuals