local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Orange",
	Description = "Orange nametag",
	Rarity = Enum2.SkinRarity.Common,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 500 }
}