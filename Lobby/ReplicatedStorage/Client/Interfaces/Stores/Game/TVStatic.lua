local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({ enabled = false })

return {
	["getState"] = signal,
	setEnabled = function(enabled: boolean)
		if signal().enabled == enabled then
			return
		end

		v({ enabled = enabled })
	end
}