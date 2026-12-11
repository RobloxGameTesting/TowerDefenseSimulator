local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)

local TimeFieldParticles = {}

local v = {}
local object = setmetatable({}, { __mode = "k" })

local v2 = false

local function apply(instance, state, p: number)
	local timeScale = instance.TimeScale

	if state.written ~= nil and timeScale ~= state.written then
		state.base = timeScale
	end

	v2 = true
	instance.TimeScale = math.clamp(state.base * p, 0, 1)
	v2 = false
	state.written = instance.TimeScale
	instance:SetAttribute("TimeFieldBase", state.base)
	instance:AddTag("TimeFieldScaled")
end

local function unmark(instance) -- 2 equivalent calls inferred from this helper
	instance:RemoveTag("TimeFieldScaled")
	instance:SetAttribute("TimeFieldBase", nil)
end

local function restore(instance, state) -- 2 equivalent calls inferred from this helper
	if state.connection then
		state.connection:Disconnect()
		state.connection = nil
	end

	if object[instance] == state then
		object[instance] = nil
	end

	unmark(instance) -- inferred equivalent call

	if state.written ~= nil and instance.TimeScale == state.written then
		instance.TimeScale = state.base
	end
end

local function release(state)
	if state.connections then
		for _, connection in state.connections do
			connection:Disconnect()
		end
	end

	if state.emitters then
		for k, emitter in state.emitters do
			restore(k, emitter) -- inferred equivalent call
		end
	end

	state.scale = nil
	state.emitters = nil
	state.connections = nil
end

local function watch(emitter, p)
	local base = emitter.TimeScale

	if emitter:HasTag("TimeFieldScaled") then
		local timeFieldBase = emitter:GetAttribute("TimeFieldBase")

		if typeof(timeFieldBase) == "number" then
			base = timeFieldBase
		end
	end

	if emitter:GetAttribute("TimeScale") == nil then
		emitter:SetAttribute("TimeScale", base)
	end

	local v3 = { base = base }
	object[emitter] = v3

	v3.connection = emitter:GetPropertyChangedSignal("TimeScale"):Connect(function()
		local scale = p.scale

		if not v2 and scale ~= nil and v3.connection ~= nil and emitter.TimeScale ~= v3.written then
			apply(emitter, v3, scale)
		end
	end)
	return v3
end

local function isTemplate(emitter, folder): boolean
	local parent = emitter.Parent

	while parent ~= nil and parent ~= folder do
		if parent:GetAttribute("VFXTemplate") then
			return true
		end

		parent = parent.Parent
	end

	return false
end

local function capture(folder, p)
	local emitters = {}

	for _, emitter in folder:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") or isTemplate(emitter, folder) then
			continue
		end

		emitters[emitter] = watch(emitter, p)
	end

	p.emitters = emitters
	p.connections = {
		folder.DescendantAdded:Connect(function(emitter)
			if emitter:IsA("ParticleEmitter") and p.scale ~= nil and not isTemplate(emitter, folder) then
				local v3 = watch(emitter, p)
				emitters[emitter] = v3
				apply(emitter, v3, p.scale)
			end
		end),
		folder.DescendantRemoving:Connect(function(descendant)
			local v3 = emitters[descendant]

			if v3 then
				emitters[descendant] = nil
				restore(descendant, v3) -- inferred equivalent call
			end
		end)
	}
end

CollectionService:GetInstanceAddedSignal("TimeFieldScaled"):Connect(function(emitter)
	if not emitter:IsA("ParticleEmitter") or object[emitter] ~= nil then
		return
	end

	local timeFieldBase = emitter:GetAttribute("TimeFieldBase")
	unmark(emitter) -- inferred equivalent call

	if typeof(timeFieldBase) == "number" then
		emitter.TimeScale = timeFieldBase
	end
end)

TimeField.onRefresh(function()
	for k, v3 in v do
		local scaleFor = TimeField.scaleFor(k)

		if scaleFor == 1 then
			if v3.emitters ~= nil then
				release(v3)
			end
		else
			if v3.emitters == nil then
				capture(k, v3)
			end

			local v4 = scaleFor ~= v3.scale
			v3.scale = scaleFor

			for k2, emitter in v3.emitters do
				if v4 or k2.TimeScale ~= emitter.written then
					apply(k2, emitter, scaleFor)
				end
			end
		end
	end
end)

function TimeFieldParticles.track(p)
	local v3 = {}
	v[p] = v3
	return function()
		if v[p] == v3 then
			v[p] = nil
		end

		release(v3)
	end
end

return TimeFieldParticles