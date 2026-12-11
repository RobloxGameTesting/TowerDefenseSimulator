local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
require(ReplicatedStorage.Shared.Types.StatusEffects)

local StatusEffectRenderer = {}
StatusEffectRenderer.__index = StatusEffectRenderer

local v = {}
local v2 = { Stunned = "Stun" }

local function getVisuals(p: string)
	if v[p] ~= nil then
		return v[p]
	end

	local visuals = script.Parent:FindFirstChild("Visuals")

	if visuals then
		local v3 = { p }
		local v4 = v2[p]

		if v4 then
			table.insert(v3, v4)
		end

		for _, v5 in v3 do
			local child = visuals:FindFirstChild(`{v5}Visuals`)

			if child then
				local module = require(child)
				v[p] = module
				return v[p]
			end
		end
	end

	v[p] = nil
	return nil
end

function StatusEffectRenderer.new(entity, p, p2)
	local object = setmetatable({}, StatusEffectRenderer)

	object._entity = entity
	object._activeEffects = {}
	object._cleanupData = {}
	object._maid = Maid.new()
	object._replicator = p2 or TagReplicator.getReplicatorEntityFromFolder(p)

	if not p2 then
		object._maid:Mark(object._replicator)
	end

	object.Changed = Signal.new()
	object._maid:Mark(object.Changed)

	local function onChanged(p3: string, p4)
		if p4 then
			if object._activeEffects[p3] then
				object._activeEffects[p3] = p4
				local visuals = getVisuals(p3)

				if visuals and visuals.onUpdated then
					visuals.onUpdated(object._entity, p4, object._cleanupData[p3])
				end
			else
				object._activeEffects[p3] = p4
				local visuals = getVisuals(p3)

				if visuals and visuals.onAdded then
					object._cleanupData[p3] = visuals.onAdded(object._entity, p4)
				end
			end
		else
			local activeEffect = object._activeEffects[p3]

			if activeEffect then
				local visuals = getVisuals(p3)

				if visuals and visuals.onRemoved then
					visuals.onRemoved(object._entity, activeEffect, object._cleanupData[p3])
				end

				object._activeEffects[p3] = nil
				object._cleanupData[p3] = nil
			end
		end

		object.Changed:Fire(p3, p4 ~= nil)
	end

	object._maid:Mark(object._replicator.Changed:Connect(onChanged))

	for k, v3 in object._replicator:GetAllStates() do
		task.spawn(onChanged, k, v3)
	end

	return object
end

function StatusEffectRenderer:has(p: string): boolean
	return self._activeEffects[p] ~= nil
end

function StatusEffectRenderer:hasAnyWithTag(p: string): boolean
	for _, activeEffect in self._activeEffects do
		for _, v3 in activeEffect.tags or {} do
			if v3 == p then
				return true
			end
		end
	end

	return false
end

function StatusEffectRenderer:get(p: string)
	return self._activeEffects[p]
end

function StatusEffectRenderer:destroy()
	for k, activeEffect in self._activeEffects do
		local visuals = getVisuals(k)

		if visuals and visuals.onRemoved then
			visuals.onRemoved(self._entity, activeEffect, self._cleanupData[k])
		end
	end

	table.clear(self._activeEffects)
	table.clear(self._cleanupData)
	self._maid:Sweep()
	setmetatable(self, nil)
end

return StatusEffectRenderer