local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({ serverCount = {} })
local ServerCountStore = {}
ServerCountStore.getState = signal

function ServerCountStore.getServerCount()
	return signal().serverCount
end

function ServerCountStore.updateServerCount(p)
	local v2 = signal()

	if tbl.deepCompare(v2.serverCount, p) then
		return
	end

	local clone = tbl.clone(v2)
	clone.serverCount = p or v2.serverCount
	v(clone)
end

return ServerCountStore