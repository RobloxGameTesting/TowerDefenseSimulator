local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local RunService = game:GetService("RunService")

local particles = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Particles")
local ParticleLODController = require(ReplicatedStorage.Client.Modules.ParticleLODController)
local FrostVisuals = {}

function FrostVisuals.onAdded(data, _)
	local hitbox = data.Hitbox or data.Part

	if not hitbox then
		return nil
	end

	local frost = particles:FindFirstChild("Frost")

	if not frost then
		return nil
	end

	local oneShotMultiplier = ParticleLODController.getOneShotMultiplier(hitbox.Position)
	local clones = {}

	for _, child in frost:GetChildren() do
		local clone = child:Clone()
		clone.Parent = hitbox

		if clone:IsA("ParticleEmitter") then
			local emitCount = clone:GetAttribute("EmitCount")

			if emitCount then
				local scaleEmitCount = ParticleLODController.scaleEmitCount(emitCount, oneShotMultiplier)

				if scaleEmitCount > 0 then
					clone:Emit(scaleEmitCount)
				end
			end

			clone.Enabled = true
		end

		table.insert(clones, clone)
	end

	local rootJoint = nil
	local c0 = nil
	local heartbeatConnection = nil

	if not (data.StatusEffectRenderer and data.StatusEffectRenderer:has(Enum2.StatusEffect.Boss)) then
		local model = data.Model

		if model then
			for _, motor6D in model:GetDescendants() do
				if motor6D:IsA("Motor6D") and motor6D.Name == "RootJoint" then
					c0 = motor6D.C0
					rootJoint = motor6D
					break
				end
			end
		end

		if rootJoint and c0 then
			heartbeatConnection = RunService.Heartbeat:Connect(function()
				if rootJoint and rootJoint.Parent then
					local v = (math.random() - 0.5) * 0.12
					local v2 = (math.random() - 0.5) * 0.12
					local v3 = (math.random() - 0.5) * 0.12
					rootJoint.C0 = c0 * CFrame.Angles(v, v2, v3)
				end
			end)
		end
	end

	return {
		particles = clones,
		rootJoint = rootJoint,
		originalC0 = c0,
		connection = heartbeatConnection
	}
end

function FrostVisuals.onRemoved(_, _, data)
	if not data then
		return
	end

	if data.connection then
		data.connection:Disconnect()
	end

	if data.rootJoint and data.originalC0 then
		data.rootJoint.C0 = data.originalC0
	end

	if data.particles then
		for _, emitter in data.particles do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = false
				task.delay(emitter.Lifetime.Max, function()
					emitter:Destroy()
				end)
			else
				emitter:Destroy()
			end
		end
	end
end

return FrostVisuals