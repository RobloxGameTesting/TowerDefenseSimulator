local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({})

local TowerStore = { TowerAdded = Signal.new(), TowerRemoved = Signal.new() }

TowerStore.getState = signal

function TowerStore.addTower(p, p2, p3)
	assert(p, "Tower model is nil")

	local v2 = signal()

	if v2[p] then
		return
	end

	local clone = tbl.clone(v2)
	clone[p] = p2
	v(clone)
	TowerStore.TowerAdded:Fire(p3 or p2)
end

function TowerStore.removeTower(p, p2)
	assert(p, "Tower model is nil")

	local v2 = signal()
	local v3 = v2[p]

	if not v3 then
		return
	end

	local clone = tbl.clone(v2)
	clone[p] = nil
	v(clone)
	TowerStore.TowerRemoved:Fire(p2 or v3)
end

return TowerStore