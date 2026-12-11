local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Inverted",
	Description = "Inverted nametag",
	Rarity = Enum2.SkinRarity.Rare,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 2000 }
}