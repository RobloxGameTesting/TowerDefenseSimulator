local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local colors = {
	[Enum2.Rarity.Common] = Color3.fromRGB(162, 162, 162),
	[Enum2.Rarity.Uncommon] = Color3.fromRGB(85, 255, 127),
	[Enum2.Rarity.Rare] = Color3.fromRGB(0, 170, 255),
	[Enum2.Rarity.Legendary] = Color3.fromRGB(170, 85, 255),
	[Enum2.Rarity.Golden] = Color3.fromRGB(255, 223, 0),
	[Enum2.Rarity.Mythic] = Color3.fromRGB(255, 52, 255),
	[Enum2.Rarity.Ultimate] = Color3.fromRGB(255, 67, 174),
	[Enum2.Rarity.Exclusive] = Color3.fromRGB(255, 0, 0),
	[Enum2.Rarity.Event] = Color3.fromRGB(255, 0, 0),
	[Enum2.Rarity.Developer] = Color3.fromRGB(0, 255, 255)
}

local function mapRarityToUniversalRarity(p: string, p2: string)
	local v = nil
	local v2 = {
		skin = "SkinRarity",
		flair = "FlairRarity",
		sticker = "StickerRarity",
		crate = "CrateItemRarity",
		consumable = "ConsumableRarity"
	}

	if p == "tower" then
		return ({
			[Enum2.TowerCategory.Starter] = Enum2.Rarity.Uncommon,
			[Enum2.TowerCategory.Intermediate] = Enum2.Rarity.Common,
			[Enum2.TowerCategory.Advanced] = Enum2.Rarity.Rare,
			[Enum2.TowerCategory.Hardcore] = Enum2.Rarity.Legendary,
			[Enum2.TowerCategory.Exclusive] = Enum2.Rarity.Exclusive,
			[Enum2.TowerCategory.Event] = Enum2.Rarity.Golden
		})[p2]
	end

	if v2[p] then
		v = Enum2[v2[p]].ToString(p2)
	end

	if not v then
		error(`Invalid rarity provided for type: {p}`)
	end

	return Enum2.Rarity[v]
end

return {
	getUniversalRarity = mapRarityToUniversalRarity,
	getRarityColor = function(p: string)
		return colors[p] or colors[Enum2.Rarity.Common]
	end
}