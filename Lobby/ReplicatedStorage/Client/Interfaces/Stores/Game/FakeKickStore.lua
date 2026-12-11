local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({ enabled = false, text = "" })

return {
	["getState"] = signal,
	setEnabled = function(enabled: boolean, value: string?)
		local v2 = signal()
		local text = value or ""

		if v2.enabled == enabled and v2.text == text then
			return
		end

		v({ enabled = enabled, text = text })
	end
}