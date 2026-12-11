local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({})
local AreaIndicatorStore = {}
AreaIndicatorStore.getState = signal

function AreaIndicatorStore.create(p, p2)
	local clone = tbl.clone(signal())
	clone[p] = p2
	v(clone)
end

function AreaIndicatorStore.remove(p)
	local v2 = signal()

	if v2[p] == nil then
		return
	end

	local clone = tbl.clone(v2)
	clone[p] = nil
	v(clone)
end

return AreaIndicatorStore