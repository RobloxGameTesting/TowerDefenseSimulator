local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Rainy",
	Description = "Oh, this is so sad!",
	Rarity = Enum2.SkinRarity.Legendary,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 5000 }
}