local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local v = {}

local signal, v2 = Charm.signal(v)

return {
	["getState"] = signal,
	update = function(p)
		v2(p or v)
	end
}