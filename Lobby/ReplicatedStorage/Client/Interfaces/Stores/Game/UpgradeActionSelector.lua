local ReplicatedStorage = game:GetService("ReplicatedStorage")

local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local UpgradeActionSelector = {}

function UpgradeActionSelector.select(data)
	return {
		units = data.units,
		globalOptionsCoolDown = data.globalOptionsCoolDown,
		globalOptionsStart = data.globalOptionsStart
	}
end

function UpgradeActionSelector.isEqual(data, data2): boolean
	if not (data.globalOptionsCoolDown == data2.globalOptionsCoolDown and data.globalOptionsStart == data2.globalOptionsStart) then
		return false
	end

	if data.units == data2.units or tbl.deepCompare(data.units, data2.units) then
		return true
	end

	return false
end

return UpgradeActionSelector