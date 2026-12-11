local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({})
local NewTooltipStore = {}
NewTooltipStore.getState = signal

function NewTooltipStore.addOrUpdate(p)
	local v2 = signal()

	if v2[p.name] == p then
		return
	end

	local clone = table.clone(v2)
	clone[p.name] = p
	v(clone)
end

function NewTooltipStore.remove(p: string)
	local v2 = signal()

	if v2[p] == nil then
		return
	end

	local clone = table.clone(v2)
	clone[p] = nil
	v(clone)
end

return NewTooltipStore