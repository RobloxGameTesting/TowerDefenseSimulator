local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({ enabled = false })
local GlitchScreenStore = {}
GlitchScreenStore.getState = signal

function GlitchScreenStore.getEnabled()
	return signal().enabled
end

function GlitchScreenStore.setEnabled(enabled: boolean)
	if signal().enabled == enabled then
		return
	end

	v({ enabled = enabled })
end

return GlitchScreenStore