local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({ enabled = false })
local BlackOut = {}
BlackOut.getState = signal

function BlackOut.getEnabled()
	return signal().enabled
end

function BlackOut.setEnabled(enabled: boolean)
	if signal().enabled == enabled then
		return
	end

	v({ enabled = enabled })
end

return BlackOut