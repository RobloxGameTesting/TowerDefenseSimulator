local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Content = require(ReplicatedStorage.Shared.Modules.Content)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local content = Content("Consumables")

local v = { Enum2.ConsumableRarity.Rare, Enum2.ConsumableRarity.Epic, Enum2.ConsumableRarity.Legendary }

local function assertEq(p, value: string?) -- 3 equivalent calls inferred from this helper
	if p then
		return p
	end

	return error(value or "Assertion failed", 1e999)
end

local function getWeightedEntries(p)
	local weightedEntries = {}

	if p.Consumables.Items then
		for _, item in p.Consumables.Items do
			local asset = Asset("Consumables", item)

			if not asset then
				continue
			end

			local rarity = asset.Rarity
			local rarity2 = p.Consumables.Rarities[rarity]

			if rarity2 and rarity2 > 0 then
				table.insert(weightedEntries, {
					weight = rarity2,
					value = { name = item, rarity = rarity }
				})
			end
		end
	else
		for k, rarity in p.Consumables.Rarities do
			for _, child in content:GetChildren() do
				local asset = Asset("Consumables", child.Name)

				if asset and asset.Rarity == k and rarity > 0 then
					table.insert(weightedEntries, {
						weight = rarity,
						value = { name = child.name, rarity = k }
					})
				end
			end
		end
	end

	return weightedEntries
end

return function(p: string, p2: number)
	local asset = Asset("NewCrates", p)

	assertEq(asset, "Invalid crate: " .. p) -- inferred equivalent call
	assertEq(asset.Consumables, "Crate has no contents") -- inferred equivalent call

	local weightedEntries = getWeightedEntries(asset)
	assertEq(#weightedEntries > 0, "You have no consumables that can be unlocked from this crate.") -- inferred equivalent call

	local rarities = {}
	local total = 0

	for _, weightedEntry in weightedEntries do
		if not table.find(rarities, weightedEntry.value.rarity) then
			table.insert(rarities, weightedEntry.value.rarity)
		end
	end

	local v2 = false

	for _, v3 in rarities do
		if not table.find(v, v3) then
			v2 = true
			break
		end
	end

	for _, weightedEntry in pairs(weightedEntries) do
		local weight = weightedEntry.weight

		if
			p2 > 0
			and table.find(v, weightedEntry.value.rarity)
			and (v2 or weightedEntry.value.rarity == tostring(Enum2.ConsumableRarity.Legendary))
		then
			weight *= p2 + 1
		end

		weightedEntry.weight = weight
		total += weight
	end

	return { entries = weightedEntries, maxWeight = total }
end