local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local CrateData = require(ReplicatedStorage.Shared.Modules.CrateData)
local RarityWeights = require(ReplicatedStorage.Shared.Data.SharedData.RarityWeights)

local function hasTower(p, p2: string): boolean
	return p[p2] ~= nil
end

local function hasSkin(p, p2: string, k: string): boolean -- 1 equivalent call inferred from this helper
	local v = p[p2]

	if not v then
		return false
	end

	for _, v2 in pairs(v) do
		if v2.Name == k then
			return true
		end
	end

	return false
end

local function assertEq(p, value: string?) -- 3 equivalent calls inferred from this helper
	if p then
		return p
	end

	return error(value or "Assertion failed", 1e999)
end

local function getWeightedEntries(p, _, p2, p3: number, _: boolean?)
	local weightedEntries = {}

	for k, content in pairs(p.Contents) do
		for _, tower in pairs(content) do
			local v
			v = hasSkin(p2, tower, k) -- inferred equivalent call

			if v then
				continue
			end

			local asset = Asset("Troops", tower)

			if not asset then
				continue
			end

			local v2 = asset.Properties.SkinData[k]

			if not v2 then
				continue
			end

			local rarity = v2.Rarity

			if not rarity then
				continue
			end

			local weight = p.Weights and p.Weights[rarity] or RarityWeights(rarity, p3)

			if weight then
				table.insert(weightedEntries, {
					weight = weight,
					value = { rarity = rarity, tower = tower, skin = k }
				})
			end
		end
	end

	return weightedEntries
end

return function(p: string, p2, p3, p4: number, flag: boolean?)
	local v = CrateData[p]

	assertEq(v, "Invalid crate: " .. p) -- inferred equivalent call
	assertEq(v.Contents, "Crate has no contents") -- inferred equivalent call

	local weightedEntries = getWeightedEntries(v, p2, p3, p4, flag)
	assertEq(#weightedEntries > 0, "You have no tower skins that can be unlocked from this crate.") -- inferred equivalent call
	local total = 0

	for _, weightedEntry in pairs(weightedEntries) do
		total += weightedEntry.weight
	end

	return { entries = weightedEntries, maxWeight = total }
end