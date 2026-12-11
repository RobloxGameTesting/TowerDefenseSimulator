local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Shared.Types.PVPConstantTypes)
local PVPConstants = require(script.Parent.PVPConstants)
local PVPUtilities = {}

function PVPUtilities.getSpawnAmount(p: number, data, value: number)
	local purchaseAmountEndWave = data.PurchaseAmountEndWave or value or 40
	local startWave = data.StartWave or 1
	local purchaseAmount = data.PurchaseAmount or 1
	local purchaseAmountEnd = data.PurchaseAmountEnd or purchaseAmount

	local v = math.floor(purchaseAmountEnd * math.min(math.max(p - startWave, 0) / purchaseAmountEndWave, 1) + purchaseAmount)
	return if v == v then v else purchaseAmountEnd
end

function PVPUtilities.getRankFromRating(p: number)
	local unranked = Enum2.Rank.Unranked
	local v = PVPConstants.RANK_DATA[unranked]

	local v2 = tonumber(p) or 0

	for k, v3 in PVPConstants.RANK_DATA do
		if v3.RankRange.Min <= v2 and v2 <= v3.RankRange.Max then
			return k, v3
		end
	end

	return unranked, v
end

function PVPUtilities.getRankAverages(items, flag: boolean)
	local rankAverages = {}
	local v = {}

	for _, item in items do
		local rankAverage = rankAverages[item.Team]
		local rating

		if flag then
			rating = item.Session.Data.RankedPVPRating.Rating
		else
			rating = item.Session.Data.CasualPVPRating.Rating
		end

		if rankAverage == nil then
			local v2 = { Rating = rating.Rating }
			rankAverages[item.Team] = v2
		else
			rankAverage.Rating += rating.Rating
		end

		v[item.Team] = (v[item.Team] or 0) + 1
	end

	for k, _ in rankAverages do
		for k2, _ in rankAverages[k] do
			rankAverages[k][k2] /= v[k]
		end
	end

	return rankAverages
end

return PVPUtilities