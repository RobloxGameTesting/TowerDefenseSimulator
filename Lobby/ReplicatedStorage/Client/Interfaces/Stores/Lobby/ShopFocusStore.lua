local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages

local Charm = require(Packages.Charm)

local signal, v = Charm.signal({})

return {
	["getShopFocusData"] = signal,
	setShopFocusData = function(options)
		v(table.clone(options or {}))
	end
}