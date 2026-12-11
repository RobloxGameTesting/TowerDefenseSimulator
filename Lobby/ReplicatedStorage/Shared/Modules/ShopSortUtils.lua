local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules

local Enum2 = require(Modules.Enum)
local ShopCostUtils = require(Modules.ShopCostUtils)

local ShopSortUtils = {}

local v = { robux = 1, gems = 2, coins = 3 }

local v2 = {
	coins = NumberRange.new(300, 50000),
	gems = NumberRange.new(100, 1000),
	robux = NumberRange.new(50, 200)
}

local function getItemIdentity(data)
	return table.concat({
		tostring(data.type or ""),
		tostring(data.tower or ""),
		tostring(data.skin or ""),
		(tostring(data.name or data.stat or ""))
	}, ":")
end

local function getCostRange(p, currencyName: string, p2)
	if p2 and type(p.type) == "string" then
		local v3 = p2[p.type:lower()]
		local v4

		if type(v3) == "table" then
			v4 = v3[currencyName] or v3[currencyName:lower()]
		end

		if type(v4) == "table" then
			local minimum = v4.minimum
			local maximum = v4.maximum

			if type(minimum) == "number" and type(maximum) == "number" and minimum > 0 and minimum < maximum then
				return NumberRange.new(minimum, maximum)
			end
		end
	end

	return v2[currencyName:lower()]
end

function ShopSortUtils.getCurrencyPriority(p, flag: boolean?)
	if type(p) ~= "table" then
		return 1e999
	end

	local costs = ShopCostUtils.normalizeCosts(p)

	if flag and #costs > 1 then
		return 0
	end

	if type(p.gamepassId) == "number" then
		return 1
	end

	local minValue = 1e999

	for _, cost in costs do
		local currencyName = ShopCostUtils.getCurrencyName(cost.currency)
		local v3 = currencyName and v[currencyName:lower()]

		if v3 then
			minValue = math.min(minValue, v3)
		end
	end

	return minValue
end

function ShopSortUtils.getItemPosition(p, p2)
	if type(p) ~= "table" then
		return 0.5
	end

	local v3 = nil

	for _, v4 in ShopCostUtils.normalizeCosts(p) do
		local currencyName = ShopCostUtils.getCurrencyName(v4.currency)
		local v5 = currencyName and getCostRange(p, currencyName, p2)

		if not (v5 and type(v4.value) == "number") then
			continue
		end

		local costPosition = ShopCostUtils.normalizeCostPosition(v4.value, v5)

		if v3 then
			v3 = math.min(v3, costPosition)
		else
			v3 = costPosition
		end
	end

	return v3 or 0.5
end

function ShopSortUtils.getItemPersonalizationDistance(p, value: number, p2)
	local v3

	if type(p) == "table" then
		v3 = tonumber(p.personalizationPosition)
	end

	local selected = v3 or ShopSortUtils.getItemPosition(p, p2)
	return math.abs(selected - math.clamp(value, 0, 1)), selected
end

function ShopSortUtils.getCratePosition(p)
	if type(p) == "table" and p.type == "crate" then
		return ShopSortUtils.getItemPosition(p)
	end

	return 0.5
end

function ShopSortUtils.getCratePersonalizationDistance(p, value: number)
	local cratePosition = ShopSortUtils.getCratePosition(p)
	return math.abs(cratePosition - math.clamp(value, 0, 1)), cratePosition
end

function ShopSortUtils.personalizeItem(p, value: number, p2)
	local clone = table.clone(p)
	local itemPersonalizationDistance, personalizationPosition = ShopSortUtils.getItemPersonalizationDistance(
		clone,
		value,
		p2
	)

	clone.personalizationPosition = personalizationPosition
	clone.personalizationDistance = itemPersonalizationDistance

	if clone.type == "crate" then
		clone.personalizationPlayerPosition = math.clamp(value, 0, 1)
	end

	return clone
end

function ShopSortUtils.getCrateCategoryPriority(p, p2): number
	local v3 = tonumber(p2)
	local v4 = v3 == nil or math.clamp(v3, 0, 1) >= 0.5

	if p == Enum2.CrateCategory.Robux then
		return if v4 then 1 else 2
	elseif p == Enum2.CrateCategory.Default then
		return if v4 then 2 else 1
	else
		if p == Enum2.CrateCategory.Consumables then
			return 3
		end

		return if p == Enum2.CrateCategory.Event then 4 else 1e999
	end
end

function ShopSortUtils.compareTowers(p, p2): boolean
	local category = tonumber(p.category) or 1e999
	local category2 = tonumber(p2.category) or 1e999

	if category ~= category2 then
		return category < category2
	end

	local currencyPriority = ShopSortUtils.getCurrencyPriority(p, true)
	local currencyPriority2 = ShopSortUtils.getCurrencyPriority(p2, true)

	if currencyPriority ~= currencyPriority2 then
		return currencyPriority < currencyPriority2
	end

	if p.locked == p2.locked then
		return getItemIdentity(p) < getItemIdentity(p2)
	end

	return p.locked ~= true
end

function ShopSortUtils.compareItems(data, data2)
	local personalizationDistance = tonumber(data.personalizationDistance)
	local personalizationDistance2 = tonumber(data2.personalizationDistance)

	if personalizationDistance or personalizationDistance2 then
		if
			personalizationDistance
			and personalizationDistance2
			and personalizationDistance ~= personalizationDistance2
		then
			return personalizationDistance < personalizationDistance2
		end

		if personalizationDistance ~= nil and personalizationDistance2 == nil then
			return true
		end

		if personalizationDistance == nil and personalizationDistance2 ~= nil then
			return false
		end
	end

	if data.type == "tower" and data2.type == "tower" then
		return ShopSortUtils.compareTowers(data, data2)
	end

	local rarity = tonumber(data.rarity) or -1e999
	local rarity2 = tonumber(data2.rarity) or -1e999

	if rarity ~= rarity2 then
		return rarity2 < rarity
	end

	local currencyPriority = ShopSortUtils.getCurrencyPriority(data)
	local currencyPriority2 = ShopSortUtils.getCurrencyPriority(data2)

	if currencyPriority == currencyPriority2 then
		return getItemIdentity(data) < getItemIdentity(data2)
	end

	return currencyPriority < currencyPriority2
end

return ShopSortUtils