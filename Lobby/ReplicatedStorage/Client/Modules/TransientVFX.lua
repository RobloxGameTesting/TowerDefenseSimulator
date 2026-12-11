local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ParticleLODController = require(ReplicatedStorage.Client.Modules.ParticleLODController)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)

local TransientVFX = {}

local v = {}
local active = 0
local count = 0
local count2 = 0

local function getEffectPosition(instance)
	if instance:IsA("Model") then
		return instance:GetPivot().Position
	end

	if instance:IsA("BasePart") then
		return instance.Position
	end

	if instance:IsA("Attachment") then
		return instance.WorldPosition
	end

	local attachment = instance:FindFirstChildWhichIsA("Attachment", true)

	if attachment then
		return attachment.WorldPosition
	end

	local basePart = instance:FindFirstChildWhichIsA("BasePart", true)

	if basePart then
		return basePart.Position
	end

	return Vector3.new(0, 0, 0)
end

local function sanitizeInstance(part) -- 2 equivalent calls inferred from this helper
	if not part:IsA("BasePart") then
		return
	end

	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
end

function TransientVFX.sanitize(folder)
	sanitizeInstance(folder) -- inferred equivalent call

	for _, descendant in folder:GetDescendants() do
		sanitizeInstance(descendant) -- inferred equivalent call
	end
end

local function finishRecord(state) -- 2 equivalent calls inferred from this helper
	if state.destroyed then
		return
	end

	state.destroyed = true
	v[state.root] = nil
	active = math.max(0, active - 1)
	count2 += 1

	if state.destroyingConnection then
		state.destroyingConnection:Disconnect()
		state.destroyingConnection = nil
	end

	if state.unregisterLOD then
		state.unregisterLOD()
		state.unregisterLOD = nil
	end
end

local function destroyRoot(state) -- 2 equivalent calls inferred from this helper
	if state.destroyed then
		return
	end

	state.root:Destroy()

	if not state.destroyed then
		finishRecord(state) -- inferred equivalent call
	end
end

function TransientVFX.track(instance, options)
	options = options or {}
	TransientVFX.sanitize(instance)

	local v2 = v[instance]

	if v2 then
		if options.profileName then
			v2.profileName = options.profileName
		end
	else
		v2 = {
			root = instance,
			profileName = options.profileName,
			destroyed = false,
			destroyingConnection = nil,
			unregisterLOD = nil
		}

		v[instance] = v2
		active += 1
		count += 1

		v2.destroyingConnection = instance.Destroying:Once(function()
			finishRecord(v2) -- inferred equivalent call
		end)
	end

	if options.registerLOD ~= false and not v2.unregisterLOD then
		v2.unregisterLOD = ParticleLODController.registerRoot(instance, function()
			return (getEffectPosition(instance))
		end)
	end

	if options.ttl then
		local v3 = math.max(0, options.ttl)
		task.delay(v3, function()
			destroyRoot(v2) -- inferred equivalent call
		end)
	end

	return function()
		destroyRoot(v2) -- inferred equivalent call
	end
end

function TransientVFX.getDebugStats()
	return { active = active, created = count, destroyed = count2 }
end

local function countContainer(folder)
	if not folder then
		return 0, 0, 0, 0
	end

	local v2 = #folder:GetChildren()
	local count3 = 0
	local count4 = 0
	local count5 = 0

	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("BasePart") then
			count3 += 1

			if descendant.CastShadow then
				count4 += 1
			end
		elseif descendant:IsA("ParticleEmitter") then
			count5 += 1
		end
	end

	return v2, count3, count4, count5
end

local function countTrackedTerrainRoots()
	local terrain = workspace:FindFirstChildOfClass("Terrain")

	if not terrain then
		return 0
	end

	local count3 = 0

	for k in v do
		if k:IsDescendantOf(terrain) then
			count3 += 1
		end
	end

	return count3
end

local total = 0
Scheduler.add("TransientVFXDiagnostics", RunService.Heartbeat, function(p: number)
	total += p

	if total < 2 then
		return
	end

	total = 0

	local v2, v3, v4, v5 = countContainer(workspace:FindFirstChild("Trash"))
	local _, v6, _, v7 = countContainer(workspace.CurrentCamera)

	Scheduler.customProfile("PerfDiag_TrashChildren", v2)
	Scheduler.customProfile("PerfDiag_TrashBaseParts", v3)
	Scheduler.customProfile("PerfDiag_TrashShadowCasters", v4)
	Scheduler.customProfile("PerfDiag_TrashParticles", v5)
	Scheduler.customProfile("PerfDiag_CameraBaseParts", v6)
	Scheduler.customProfile("PerfDiag_CameraParticles", v7)
	Scheduler.customProfile("PerfDiag_TerrainTransientRoots", countTrackedTerrainRoots())
	Scheduler.customProfile("PerfDiag_TransientVFXActive", active)
	Scheduler.customProfile("PerfDiag_TransientVFXCreated", count)
	Scheduler.customProfile("PerfDiag_TransientVFXDestroyed", count2)
end)

return TransientVFX