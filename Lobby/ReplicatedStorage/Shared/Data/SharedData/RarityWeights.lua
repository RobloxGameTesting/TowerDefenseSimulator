local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local v = {
	Enum2.SkinRarity.Rare,
	Enum2.SkinRarity.Legendary,
	Enum2.SkinRarity.Golden,
	Enum2.SkinRarity.Event,
	Enum2.SkinRarity.Exclusive
}

local RarityWeights = {
	[Enum2.SkinRarity.Common] = 40,
	[Enum2.SkinRarity.Uncommon] = 25,
	[Enum2.SkinRarity.Rare] = 10,
	[Enum2.SkinRarity.Legendary] = 5,
	[Enum2.SkinRarity.Golden] = 1,
	[Enum2.SkinRarity.Event] = 1,
	[Enum2.SkinRarity.Exclusive] = 1
}

setmetatable(RarityWeights, {
	__call = function(p, p2, p3: number)
		local v2 = not table.find(v, p2) and 0 or p3
		return p[p2] * (v2 + 1)
	end,
	__newindex = function()
		error("Attempt to modify read-only table")
	end
})

return RarityWeights