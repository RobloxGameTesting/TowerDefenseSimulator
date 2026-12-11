local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Mirror",
	Description = "A reflection",
	Rarity = Enum2.SkinRarity.Uncommon,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 1000 }
}