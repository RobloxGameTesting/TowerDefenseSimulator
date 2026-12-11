local CollectionService = game:GetService("CollectionService")
game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TagReplicator = {}
TagReplicator.__index = TagReplicator

local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local AttributeSerializer = require(ReplicatedStorage.Shared.Modules.AttributeSerializer)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local Deserialize = AttributeSerializer.Deserialize
local Serialize = AttributeSerializer.Serialize
local Sanitize = AttributeSerializer.Sanitize

local VALUE_OBJECT_OVERRIDES = SharedGameConstants.VALUE_OBJECT_OVERRIDES

local v = {}
local v2 = {}
local v3 = {}
local v4 = { Total = 0 }

local v5 = Signal.new()
local v6 = Signal.new()

local v7 = {
	TowerReplicator = "TagReplicator_AttributeChanged_Tower",
	StatusEffects = "TagReplicator_AttributeChanged_StatusEffects",
	Attributes = "TagReplicator_AttributeChanged_Attributes",
	AbilityEffects = "TagReplicator_AttributeChanged_AbilityEffects",
	Stuns = "TagReplicator_AttributeChanged_Stuns",
	Abilities = "TagReplicator_AttributeChanged_Abilities",
	AbilityData = "TagReplicator_AttributeChanged_AbilityData",
	Queues = "TagReplicator_AttributeChanged_Queues"
}

local v8 = {
	Tower = "TagReplicator_Lifecycle_Tower",
	StatusEffects = "TagReplicator_Lifecycle_StatusEffects",
	Attributes = "TagReplicator_Lifecycle_Attributes",
	AbilityEffects = "TagReplicator_Lifecycle_AbilityEffects",
	Stuns = "TagReplicator_Lifecycle_Stuns",
	Abilities = "TagReplicator_Lifecycle_Abilities",
	AbilityData = "TagReplicator_Lifecycle_AbilityData",
	Queues = "TagReplicator_Lifecycle_Queues"
}

local function getProfileKind(folder) -- 1 equivalent call inferred from this helper
	if not folder then
		return "Unknown"
	end

	if folder.Name == "TowerReplicator" then
		return "Tower"
	end

	return folder.Name
end

local function getAttributeProfileLabel(folder) -- 1 equivalent call inferred from this helper
	return v7[folder.Name] or "TagReplicator_AttributeChanged_Other"
end

local function getLifecycleProfileLabel(profileKind) -- 1 equivalent call inferred from this helper
	return v8[profileKind] or "TagReplicator_Lifecycle_Other"
end

local function bumpActiveCount(profileKind, p) -- 2 equivalent calls inferred from this helper
	v4.Total += p
	v4[profileKind] = (v4[profileKind] or 0) + p

	if v4[profileKind] <= 0 then
		v4[profileKind] = nil
	end
end

local function hookStateObject(object, child)
	local name = child.Name
	object.Maid:Mark(child.Changed:Connect(function()
		debug.profilebegin("TagReplicator_ValueChanged")
		local value = child.Value

		if object.AttributeConnections[name] then
			object.AttributeConnections[name]:Fire(value)
		end

		object.Changed:Fire(name, value)
		debug.profileend()
	end))

	object.Changed:Fire(name, child.Value)
end

local function isReplicatorAlive(p) -- 4 equivalent calls inferred from this helper
	return p and p.Maid ~= nil
end

function TagReplicator._new(folder)
	local object = setmetatable({}, TagReplicator)

	object.Maid = Maid.new()

	object.Changed = Signal.new()
	object.Maid:Mark(object.Changed)

	object.Folder = folder
	object.State = {}
	object.RawState = {}

	object.AttributeConnections = {}
	object._profileKind = getProfileKind(folder) -- inferred equivalent call
	object._attributeProfileLabel = getAttributeProfileLabel(folder) -- inferred equivalent call
	object._lifecycleProfileLabel = getLifecycleProfileLabel(object._profileKind) -- inferred equivalent call
	debug.profilebegin("TagReplicator_Create")
	debug.profilebegin(object._lifecycleProfileLabel)
	bumpActiveCount(object._profileKind, 1) -- inferred equivalent call
	debug.profileend()
	debug.profileend()

	object.Maid:Mark(object.Folder.AttributeChanged:Connect(function(attributeName)
		debug.profilebegin("TagReplicator_AttributeChanged")
		debug.profilebegin(object._attributeProfileLabel)
		local attribute = object.Folder:GetAttribute(attributeName)

		if object.RawState[attributeName] ~= attribute then
			object.RawState[attributeName] = attribute

			if attribute ~= nil then
				attribute = Deserialize(attribute)
			end

			object.State[attributeName] = attribute
			object.Changed:Fire(attributeName, attribute)

			if object.AttributeConnections[attributeName] then
				object.AttributeConnections[attributeName]:Fire(attribute)
			end
		end

		debug.profileend()
		debug.profileend()
	end))

	for _, child in pairs(object.Folder:GetChildren()) do
		if VALUE_OBJECT_OVERRIDES[child.Name] then
			hookStateObject(object, child)
		end
	end

	object.Maid:Mark(object.Folder.ChildAdded:Connect(function(child)
		debug.profilebegin("TagReplicator_ChildAdded")

		if VALUE_OBJECT_OVERRIDES[child.Name] then
			hookStateObject(object, child)
		end

		debug.profileend()
	end))

	object.Maid:Mark(object.Changed:Connect(function(p, p2)
		object.State[p] = p2
	end))

	for k, v9 in object.Folder:GetAttributes() do
		object.RawState[k] = v9
		object.State[k] = Deserialize(v9)
	end

	return object
end

function TagReplicator:WaitForState(p)
	local sanitize = Sanitize(p)

	return TypedPromise.new(function(callback, callback2, callback3)
		if self:Get(sanitize) ~= nil then
			callback(self:Get(sanitize))
			return
		end

		local thread = task.delay(10, function()
			warn(`Potential infinite yield on WaitForState: {sanitize}`)
		end)

		local changedConnection = nil
		local function fn()
			changedConnection:Disconnect()
			task.cancel(thread)

			callback2("State was destroyed")
		end

		changedConnection = self.Changed:Connect(function(p2, p3)
			if p2 == sanitize then
				callback(p3)

				self.Maid:Unmark(fn)

				task.cancel(thread)
				changedConnection:Disconnect()
			end
		end)

		callback3(fn)
		self.Maid:Mark(fn)
	end):expect()
end

function TagReplicator.Has(p, p2): boolean
	local sanitize = Sanitize(p2)
	return p.Folder:GetAttribute(sanitize) ~= nil
end

function TagReplicator.Set(p, name, p2)
	if VALUE_OBJECT_OVERRIDES[name] then
		local child = p.Folder:FindFirstChild(name)

		if child then
			child.Value = p2
			return
		end

		local instance = Instance.new(VALUE_OBJECT_OVERRIDES[name])
		instance.Name = name
		instance.Value = p2
		instance.Parent = p.Folder

		p.Maid:Mark(instance)
	else
		local sanitize = Sanitize(name)
		p.Folder:SetAttribute(sanitize, Serialize(p2))
	end
end

function TagReplicator:Get(childName)
	if VALUE_OBJECT_OVERRIDES[childName] then
		return self.Folder:FindFirstChild(childName) and self.Folder:FindFirstChild(childName).Value
	end

	local sanitize = Sanitize(childName)
	local v9 = self.State[sanitize]

	if v9 ~= nil then
		return v9
	end

	local attribute = self.Folder:GetAttribute(sanitize)

	if attribute == nil then
		return nil
	end

	local deserialized = Deserialize(attribute)
	self.State[sanitize] = deserialized
	return deserialized
end

function TagReplicator.GetObject(p, childName)
	if VALUE_OBJECT_OVERRIDES[childName] then
		return p.Folder:FindFirstChild(childName) and p.Folder:FindFirstChild(childName)
	end
end

function TagReplicator.RefreshValueObjects(p, p2)
	for childName in pairs(VALUE_OBJECT_OVERRIDES) do
		local child = p.Folder:FindFirstChild(childName)

		if child then
			p2[child.Name] = child.Value
		end
	end
end

function TagReplicator.Hook(data, p)
	for k, v9 in next, data.Folder:GetAttributes() do
		p[Sanitize(k)] = Deserialize(v9)
	end

	for _, child in pairs(data.Folder:GetChildren()) do
		if VALUE_OBJECT_OVERRIDES[child.Name] then
			p[child.Name] = child.Value
		end
	end

	data.Maid:Mark(data.Folder.ChildAdded:Connect(function(child)
		if VALUE_OBJECT_OVERRIDES[child.Name] then
			p[child.Name] = child.Value
		end
	end))

	data.Maid:Mark(data.Changed:Connect(function(p2, p3)
		p[p2] = p3
	end))
end

function TagReplicator.GetStateChangedSignal(p, p2)
	local sanitize = Sanitize(p2)

	if not p.AttributeConnections[sanitize] then
		p.AttributeConnections[sanitize] = Signal.new()
		p.Maid:Mark(p.AttributeConnections[sanitize])
	end

	return p.AttributeConnections[sanitize]
end

function TagReplicator._initializeState(data)
	for k, v9 in pairs(data.Folder:GetAttributes()) do
		if data.AttributeConnections[k] then
			data.AttributeConnections[k]:Fire(Deserialize(v9))
		end

		data.Changed:Fire(k, v9)
	end

	for _, child in pairs(data.Folder:GetChildren()) do
		if not VALUE_OBJECT_OVERRIDES[child.Name] then
			continue
		end

		if data.AttributeConnections[child.Name] then
			data.AttributeConnections[child.Name]:Fire(child.Value)
		end

		data.Changed:Fire(child.Name, child.Value)
	end
end

function TagReplicator.GetAllStates(p)
	return p.State
end

function TagReplicator:Destroy()
	if self.Maid then
		debug.profilebegin("TagReplicator_Destroy")
		debug.profilebegin(self._lifecycleProfileLabel)
		self.Maid:Sweep()
		self.Maid = nil
		bumpActiveCount(self._profileKind, -1) -- inferred equivalent call
		debug.profileend()
		debug.profileend()
	end
end

function TagReplicator.hook(tag, callback)
	if v[tag] ~= nil then
		warn("TagReplicator.hook: tag already hooked: " .. tag)
		return
	end

	v[tag] = {}

	local v9 = {}

	local function onTagAdded(p)
		if v9[p] then
			return
		end

		local v10 = TagReplicator._new(p)
		v10._tracked = true

		local v11 = { creating = true, removed = false }

		v9[p] = v11
		v2[p] = v10
		v5:Fire(v10)

		local v12 = callback(p, v10)

		if v12 then
			if v12.Maid then
				v12.Maid:Mark(v10)
			end

			if v9[p] == v11 and not v11.removed then
				v[tag][p] = v12
			else
				v12:Destroy()
			end
		end

		if v9[p] == v11 and not v11.removed then
			v9[p] = true
		elseif v9[p] ~= true or v11.removed then
			if v2[p] == v10 then
				v6:Fire(v10)
				v2[p] = nil
			end

			v10:Destroy()
		end
	end

	local function onTagRemoved(p)
		local v10 = v9[p]

		if typeof(v10) == "table" and v10.creating then
			v10.removed = true
			v9[p] = nil
		else
			v9[p] = nil
			local v11 = v2[p]

			if v[tag][p] then
				v[tag][p]:Destroy()
				v[tag][p] = nil
			elseif v11 then
				v11:Destroy()
			end

			if v11 then
				v6:Fire(v11)
				v2[p] = nil
			end
		end
	end

	CollectionService:GetInstanceAddedSignal(tag):Connect(onTagAdded)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(onTagRemoved)

	for _, v10 in CollectionService:GetTagged(tag) do
		task.defer(onTagAdded, v10)
	end
end

function TagReplicator.getTrackedReplicator(p)
	local v9 = v2[p]

	if isReplicatorAlive(v9) then -- inferred equivalent call
		return v9
	end

	return nil
end

function TagReplicator.watchTrackedReplicator(p, callback, callback2)
	local v9 = Maid.new()
	local v10 = v2[p]

	if isReplicatorAlive(v10) then -- inferred equivalent call
		task.defer(callback, v10)
	end

	v9:Mark(v5:Connect(function(p2)
		if isReplicatorAlive(p2) and p2.Folder == p then -- inferred equivalent call
			callback(p2)
		end
	end))

	if callback2 then
		v9:Mark(v6:Connect(function(p2)
			if p2 and p2.Folder == p then
				callback2(p2)
			end
		end))
	end

	return function()
		v9:Sweep()
	end
end

function TagReplicator.getChangedReplicators(p, callback, callback2)
	local v9 = Maid.new()

	v9:Mark(v5:Connect(function(object)
		if object and object:Get("Name") == p then
			callback(object)
		end
	end))

	v9:Mark(v6:Connect(function(object)
		if object and object:Get("Name") == p then
			callback2(object)
		end
	end))

	return function()
		v9:Sweep()
	end
end

function TagReplicator.acquireReplicatorEntityFromFolder(p)
	local v9 = v2[p]

	if isReplicatorAlive(v9) then -- inferred equivalent call
		return v9, function() end
	end

	local v10 = v3[p]

	if not (v10 and v10.replicator.Maid) then
		v10 = { replicator = TagReplicator._new(p), references = 0 }

		v10.replicator._transient = true
		v3[p] = v10
	end

	v10.references += 1

	local flag = false
	return v10.replicator, function()
		if flag then
			return
		end

		flag = true
		v10.references -= 1

		if v10.references <= 0 and v3[p] == v10 then
			v3[p] = nil
			v10.replicator:Destroy()
		end
	end
end

function TagReplicator.getReplicatorEntityFromFolder(p)
	return TagReplicator._new(p)
end

function TagReplicator.getActiveCounts()
	local activeCounts = {}

	for k, v9 in v4 do
		activeCounts[k] = v9
	end

	return activeCounts
end

return TagReplicator