local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local udim = UDim2.fromOffset(0, 0)
local signal, v = Charm.signal({ tooltipType = "None", tooltipValue = {} })
local signal2, v2 = Charm.signal(udim)
local v3 = {}
local TooltipStore = {}
TooltipStore.getState = signal
TooltipStore.getPosition = signal2

function TooltipStore.registerModel(p, callback)
	v3[p] = callback

	return function()
		if v3[p] == callback then
			v3[p] = nil
		end
	end
end

function TooltipStore.getModelTooltip(p)
	while p do
		local v4 = v3[p]

		if v4 then
			return v4()
		end

		p = p.Parent
	end

	return nil
end

function TooltipStore.update(data)
	if data.tooltipPosition and signal2() ~= data.tooltipPosition then
		v2(data.tooltipPosition)
	end

	local v4 = signal()
	local v5 = {
		tooltipType = data.tooltipType,
		tooltipValue = data.tooltipValue or {}
	}

	if v4.tooltipType == v5.tooltipType and tbl.deepCompare(v4.tooltipValue, v5.tooltipValue) then
		return
	end

	v(v5)
end

return TooltipStore