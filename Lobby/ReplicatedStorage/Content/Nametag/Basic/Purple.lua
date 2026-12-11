local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Purple",
	Description = "Purple nametag",
	Rarity = Enum2.SkinRarity.Uncommon,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 1000 }
}