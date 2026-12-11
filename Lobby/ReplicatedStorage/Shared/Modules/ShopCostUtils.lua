local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local ShopCostUtils = {}

local function getField(data, p: string, p2: string) -- 3 equivalent calls inferred from this helper
	local v = data[p]

	if v == nil then
		return data[p2]
	end

	return v
end

function ShopCostUtils.getCurrencyName(value)
	if value == nil then
		return nil
	end

	local v

	if type(value) == "string" then
		v = tonumber(value) or value
	else
		v = value
	end

	return Enum2.CurrencyType.ToString(v) or tostring(value)
end

function ShopCostUtils.normalizeCost(data)
	if type(data) ~= "table" then
		return nil
	end

	local currency = data.currency or data.Type or data.Currency

	if currency == nil then
		return nil
	end

	local field = getField(data, "value", "Value") -- inferred equivalent call

	if field == nil then
		field = data.cost
	end

	if type(field) ~= "number" then
		field = nil
	end

	return {
		currency = currency,
		value = field,
		id = getField(data, "id", "Id"), -- inferred equivalent call
		giftId = getField(data, "giftId", "GiftId") -- inferred equivalent call
	}
end

function ShopCostUtils.normalizeCosts(p)
	if type(p) ~= "table" then
		return {}
	end

	local costs = {}
	local v = p.costs

	if type(v) ~= "table" then
		v = if type(p[1]) == "table" then p else nil
	end

	for _, v2 in v or {} do
		local cost = ShopCostUtils.normalizeCost(v2)

		if cost then
			table.insert(costs, cost)
		end
	end

	if #costs > 0 then
		return costs
	end

	if type(p.cost) == "table" then
		p = p.cost
	end

	local cost = ShopCostUtils.normalizeCost(p)

	if cost then
		table.insert(costs, cost)
	end

	return costs
end

function ShopCostUtils.normalizeCostPosition(p: number, range: NumberRange)
	local min = range.Min
	local max = range.Max

	if p <= 0 then
		return 0
	end

	if max <= min or min <= 0 then
		return 0.5
	end

	local v = math.log(min)
	local v2 = math.log(max)
	return (math.clamp((math.log(p) - v) / (v2 - v), 0, 1))
end

function ShopCostUtils.normalizePurchaseCosts(p)
	if type(p) ~= "table" then
		return {}
	end

	local result = {}

	if type(p.costs) == "table" then
		for _, cost in p.costs do
			if not (type(cost) == "table" and type(cost.currency) == "number") then
				continue
			end

			local cost2 = ShopCostUtils.normalizeCost(cost)

			if cost2 then
				table.insert(result, cost2)
			end
		end
	end

	local v = #result == 0 and type(p.cost) == "table" and ShopCostUtils.normalizeCost(p.cost)

	if v then
		table.insert(result, v)
	end

	return result
end

function ShopCostUtils.getCostValue(p)
	local cost = ShopCostUtils.normalizeCost(p)
	return cost and cost.value or nil
end

function ShopCostUtils.isRobuxCost(p): boolean
	local cost = ShopCostUtils.normalizeCost(p)
	return cost ~= nil and ShopCostUtils.getCurrencyName(cost.currency) == "Robux"
end

function ShopCostUtils.isFreeCost(p): boolean
	local cost = ShopCostUtils.normalizeCost(p)
	return cost ~= nil and ShopCostUtils.getCurrencyName(cost.currency) == "Free"
end

function ShopCostUtils.getRobuxProductId(p, value: number?)
	if type(value) == "number" then
		return value, false
	end

	local cost = ShopCostUtils.normalizeCost(p)

	if not cost or ShopCostUtils.getCurrencyName(cost.currency) ~= "Robux" then
		return nil, false
	end

	if type(cost.id) == "number" then
		return cost.id, false
	end

	if type(cost.value) == "number" and cost.value >= 1000000 then
		return cost.value, true
	end

	return nil, false
end

return ShopCostUtils