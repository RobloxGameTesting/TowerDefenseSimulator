local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({})
local HitmarkerStore = {}
HitmarkerStore.getState = signal

function HitmarkerStore.add(p)
	local v2 = signal()

	if v2[p] then
		return
	end

	local clone = table.clone(v2)
	clone[p] = true
	v(clone)
end

function HitmarkerStore.remove(p)
	local v2 = signal()

	if v2[p] == nil then
		return
	end

	local clone = table.clone(v2)
	clone[p] = nil
	v(clone)
end

return HitmarkerStore