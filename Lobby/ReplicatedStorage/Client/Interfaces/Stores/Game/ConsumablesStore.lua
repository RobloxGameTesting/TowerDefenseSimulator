local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({})
local ConsumablesStore = {}
ConsumablesStore.getState = signal

function ConsumablesStore.create(data)
	local clone = tbl.deepClone(signal())
	clone[data.id] = {
		id = data.id,
		range = data.range,
		target = data.target,
		color = data.color,
		owner = data.owner,
		ownerIconOffset = data.infoOffset,
		replicator = data.replicator,
		infoOffset = data.infoOffset
	}

	v(clone)
end

function ConsumablesStore.update(p)
	v((tbl.union(signal(), p)))
end

function ConsumablesStore.remove(p: string)
	local v2 = signal()

	if not v2[p] then
		return
	end

	local clone = tbl.deepClone(v2)
	clone[p] = nil
	v(clone)
end

return ConsumablesStore