local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({ Enabled = false })

return {
	["getState"] = signal,
	setEnabled = function(flag: boolean?)
		local clone = tbl.clone(signal())
		clone.Enabled = flag or false
		v(clone)
	end
}