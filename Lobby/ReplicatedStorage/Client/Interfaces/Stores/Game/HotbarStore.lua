local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({ consumablesEnabled = false })

return {
	["getState"] = signal,
	setConsumablesEnabled = function(consumablesEnabled: boolean)
		local v2 = signal()

		if v2.consumablesEnabled == consumablesEnabled then
			return
		end

		local clone = tbl.clone(v2)
		clone.consumablesEnabled = consumablesEnabled
		v(clone)
	end
}