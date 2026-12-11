local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({})
local EventMissionStore = {}
EventMissionStore.getState = signal

function EventMissionStore.add(p)
	local v2 = signal()

	for _, v3 in v2 do
		if v3.id == p.id then
			return
		end
	end

	local clone = tbl.clone(v2)
	tbl.insert(clone, p)
	v(clone)
end

function EventMissionStore.remove(p: string)
	local v2 = {}
	local flag = false

	for _, v3 in signal() do
		if v3.id == p then
			flag = true
		else
			tbl.insert(v2, v3)
		end
	end

	if flag then
		v(v2)
	end
end

return EventMissionStore