local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "SparkleTime",
	Description = "Mr. Sparkle! I am disrespectful to dirt! Can you see I am serious!",
	Rarity = Enum2.SkinRarity.Legendary,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 5000 }
}