local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local CrateData = require(ReplicatedStorage.Shared.Modules.CrateData)
local DailyPriceResolver = require(ReplicatedStorage.Shared.Data.SharedData.DailyPriceResolver)

local function getDailyPrice(p: string, p2: string, p3: string)
	local asset = Asset("Troops", p)
	local properties = asset and asset.Properties
	local skinData = properties and properties.SkinData
	local v = skinData and skinData[p2]

	if not (v and p3) then
		return false
	end

	local v2 = CrateData[p3]
	local daily = v2 and v2.Daily

	if not daily then
		return false, "Skin is not available in a crate"
	end

	local currencyType = daily.CurrencyType

	if not currencyType then
		return false, "Skin is not available in a crate"
	end

	local price = DailyPriceResolver.resolvePrice(daily.Prices, p, p2, v.Rarity)

	if price then
		return { Type = currencyType, Value = price }
	end

	return false, "Skin is not for sale"
end

return getDailyPrice