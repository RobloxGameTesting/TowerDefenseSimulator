local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)

local ParticleLODController = {}

local v = {
	{ maxDist = 18, rateMultiplier = 1, beamsEnabled = true },
	{ maxDist = 32, rateMultiplier = 0.55, beamsEnabled = true },
	{ maxDist = 48, rateMultiplier = 0.2, beamsEnabled = false },
	{ maxDist = 1e999, rateMultiplier = 0, beamsEnabled = false }
}

local v2 = {}
local v3 = SettingsController.Game:Get("Particle LOD") ~= false
local v4 = {
	registeredRoots = 0,
	tier1 = 0,
	tier2 = 0,
	tier3 = 0,
	tier4 = 0
}

local function applyTier(data, p: number)
	local v5 = v[p]

	if not v5 then
		return
	end

	local v6 = p == #v

	for i = #data.emitters, 1, -1 do
		local emitter = data.emitters[i]

		if emitter and emitter.Parent then
			local v7 = data.originalRates[emitter]

			if v7 == nil then
				v7 = emitter.Rate
				data.originalRates[emitter] = v7
			end

			emitter.Rate = v7 * v5.rateMultiplier

			if v6 and emitter.Enabled then
				emitter.Enabled = false
				data.lodDisabled[emitter] = true
			elseif not v6 and data.lodDisabled[emitter] then
				emitter.Enabled = true
				data.lodDisabled[emitter] = nil
			end
		else
			data.lodDisabled[emitter] = nil
			table.remove(data.emitters, i)
		end
	end

	for i = #data.beams, 1, -1 do
		local beam = data.beams[i]

		if beam and beam.Parent then
			if v5.beamsEnabled or not beam.Enabled then
				if v5.beamsEnabled and data.lodDisabled[beam] then
					beam.Enabled = true
					data.lodDisabled[beam] = nil
				end
			else
				beam.Enabled = false
				data.lodDisabled[beam] = true
			end
		else
			data.lodDisabled[beam] = nil
			table.remove(data.beams, i)
		end
	end

	for i = #data.trails, 1, -1 do
		local trail = data.trails[i]

		if trail and trail.Parent then
			if v5.beamsEnabled or not trail.Enabled then
				if v5.beamsEnabled and data.lodDisabled[trail] then
					trail.Enabled = true
					data.lodDisabled[trail] = nil
				end
			else
				trail.Enabled = false
				data.lodDisabled[trail] = true
			end
		else
			data.lodDisabled[trail] = nil
			table.remove(data.trails, i)
		end
	end
end

SettingsController.Game:On("Particle LOD", function(p)
	v3 = p

	if not p then
		for _, v5 in v2 do
			applyTier(v5, 1)
			v5.currentTier = 1
		end
	end
end)

local function computeTier(magnitude: number) -- 4 equivalent calls inferred from this helper
	for k, v5 in v do
		if magnitude <= v5.maxDist then
			return k
		end
	end

	return #v
end

local function countStats()
	local v5 = table.create(#v, 0)
	local count = 0

	for _, v6 in v2 do
		count += 1
		local v7 = math.clamp(v6.currentTier, 1, #v)
		v5[v7] = (v5[v7] or 0) + 1
	end

	v4 = {
		registeredRoots = count,
		tier1 = v5[1] or 0,
		tier2 = v5[2] or 0,
		tier3 = v5[3] or 0,
		tier4 = v5[4] or 0
	}

	Scheduler.customProfile("VFX LOD Roots", v4.registeredRoots)
	Scheduler.customProfile("VFX LOD Tier 1", v4.tier1)
	Scheduler.customProfile("VFX LOD Tier 2", v4.tier2)
	Scheduler.customProfile("VFX LOD Tier 3", v4.tier3)
	Scheduler.customProfile("VFX LOD Tier 4", v4.tier4)
end

function ParticleLODController.getDebugStats()
	return table.clone(v4)
end

local function isTemplate(effect, root): boolean
	local parent = effect.Parent

	while parent ~= nil and parent ~= root do
		if parent:GetAttribute("VFXTemplate") then
			return true
		end

		parent = parent.Parent
	end

	return false
end

local function trackInstance(data, effect)
	if effect:GetAttribute("NoLOD") then
		return
	end

	if
		not (effect:IsA("ParticleEmitter") or effect:IsA("Beam") or effect:IsA("Trail"))
		or isTemplate(effect, data.root)
	then
		return
	end

	if effect:IsA("ParticleEmitter") then
		table.insert(data.emitters, effect)
		data.originalRates[effect] = effect.Rate
		local v5 = v3 and data.currentTier > 1 and v[data.currentTier]

		if v5 then
			effect.Rate *= v5.rateMultiplier

			if data.currentTier == #v and effect.Enabled then
				effect.Enabled = false
				data.lodDisabled[effect] = true
			end
		end
	elseif effect:IsA("Beam") then
		table.insert(data.beams, effect)

		if v3 and data.currentTier > 1 then
			local v5 = v[data.currentTier]

			if v5 and not v5.beamsEnabled and effect.Enabled then
				effect.Enabled = false
				data.lodDisabled[effect] = true
			end
		end
	elseif effect:IsA("Trail") then
		table.insert(data.trails, effect)

		if v3 and data.currentTier > 1 then
			local v5 = v[data.currentTier]

			if v5 and not v5.beamsEnabled and effect.Enabled then
				effect.Enabled = false
				data.lodDisabled[effect] = true
			end
		end
	end
end

function ParticleLODController.registerRoot(folder, getRefPos)
	if v2[folder] then
		return function()
			ParticleLODController.unregisterRoot(folder)
		end
	end

	local v5 = {
		root = folder,
		getRefPos = getRefPos,
		emitters = {},
		beams = {},
		trails = {},
		originalRates = {},
		lodDisabled = {},
		currentTier = -1,
		destroyed = false,
		conns = {}
	}

	trackInstance(v5, folder)

	for _, descendant in folder:GetDescendants() do
		trackInstance(v5, descendant)
	end

	table.insert(v5.conns, folder.DescendantAdded:Connect(function(descendant)
		trackInstance(v5, descendant)
	end))

	table.insert(v5.conns, folder.Destroying:Once(function()
		v5.destroyed = true

		for _, conn in v5.conns do
			conn:Disconnect()
		end

		v2[folder] = nil
	end))

	v2[folder] = v5

	if v3 and workspace.CurrentCamera then
		local currentTier = computeTier((workspace.CurrentCamera.CFrame.Position - getRefPos()).Magnitude) -- inferred equivalent call

		v5.currentTier = currentTier
		applyTier(v5, currentTier)
	end

	return function()
		ParticleLODController.unregisterRoot(folder)
	end
end

function ParticleLODController.unregisterRoot(p, flag: boolean?)
	local v5 = v2[p]

	if not v5 then
		return
	end

	v5.destroyed = true

	if flag ~= false then
		applyTier(v5, 1)
	end

	for _, conn in v5.conns do
		conn:Disconnect()
	end

	v2[p] = nil
end

function ParticleLODController.registerModel(p, callback)
	return ParticleLODController.registerRoot(p, callback)
end

function ParticleLODController.unregisterModel(p)
	return ParticleLODController.unregisterRoot(p)
end

function ParticleLODController.getOneShotMultiplier(vector3: Vector3)
	if not (v3 and workspace.CurrentCamera) then
		return 1
	end

	return v[computeTier((workspace.CurrentCamera.CFrame.Position - vector3).Magnitude)].rateMultiplier -- inferred equivalent call
end

local function getRootWorldPos(instance)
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

	return if basePart then basePart.Position else nil
end

function ParticleLODController.getRootMultiplier(p)
	local rootWorldPos = getRootWorldPos(p)

	if rootWorldPos then
		return ParticleLODController.getOneShotMultiplier(rootWorldPos)
	end

	return 1
end

function ParticleLODController.scaleEmitCount(p: number, p2: number)
	if p2 <= 0 or p <= 0 then
		return 0
	end

	return (math.max(1, (math.round(p * p2))))
end

EmitterManager.setManualEmitFilter(function(p)
	return ParticleLODController.getRootMultiplier(p)
end)

EmitterManager.setOneShotEmitFilter(function(vector3: Vector3)
	if not (v3 and workspace.CurrentCamera) then
		return 1
	end

	return v[computeTier((workspace.CurrentCamera.CFrame.Position - vector3).Magnitude)].rateMultiplier -- inferred equivalent call
end)

local total = 0

Scheduler.add("ParticleLOD", RunService.Heartbeat, function(p: number)
	if not v3 then
		return
	end

	total += p

	if total < 0.25 then
		return
	end

	total = 0

	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return
	end

	local position = currentCamera.CFrame.Position

	for k, v5 in v2 do
		if v5.destroyed then
			v2[k] = nil
		else
			local currentTier = computeTier((position - v5.getRefPos()).Magnitude) -- inferred equivalent call

			if currentTier ~= v5.currentTier then
				v5.currentTier = currentTier
				applyTier(v5, currentTier)
			end
		end
	end

	countStats()
end)

return ParticleLODController