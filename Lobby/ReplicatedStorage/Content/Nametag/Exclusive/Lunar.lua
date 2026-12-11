local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Lunar",
	Description = "Happy Lunar New Year!",
	Rarity = Enum2.SkinRarity.Exclusive,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 5000 }
}