local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal(false)

return {
	["getShowButton"] = signal,
	setShowButton = function(flag: boolean)
		v(flag)
	end
}