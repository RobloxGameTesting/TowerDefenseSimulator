local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({})
local StarterPackStore = {}
StarterPackStore.getBundles = signal

function StarterPackStore.getEndTime()
	return signal().StarterPack or 0
end

function StarterPackStore.setBundles(options)
	v(table.clone(options or {}))
end

return StarterPackStore