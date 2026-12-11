local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({ enabled = false, fadeOutTime = 0 })

return {
	["getState"] = signal,
	setEnabled = function(flag: boolean?, value: number?)
		v((tbl.merge(signal(), {
			enabled = flag or false,
			fadeOutTime = value or 0
		})))
	end
}