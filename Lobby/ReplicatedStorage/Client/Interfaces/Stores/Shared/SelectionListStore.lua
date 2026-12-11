local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = {
	enabled = false,
	selected = "",
	title = "",
	values = {},
	disabled = {},
	highlight = {},
	position = UDim2.fromOffset(0, 0)
}

local signal, v2 = Charm.signal(v)

return {
	["selected"] = Signal.new(),
	getState = signal,
	update = function(p)
		v2(tbl.merge({}, v, p))
	end
}