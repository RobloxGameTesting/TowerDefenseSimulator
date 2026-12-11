local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Who knew cheap plastic and toy blasters could be so deadly?",
	Animation = 5177813223,
	Category = Enum2.CrateCategory.Default,
	Rarity = Enum2.SkinRarity.Uncommon,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 850 },
	Daily = {
		CurrencyType = Enum2.CurrencyType.Coins,
		Prices = {
			Rarities = {
				[Enum2.SkinRarity.Common] = 850,
				[Enum2.SkinRarity.Uncommon] = 1000,
				[Enum2.SkinRarity.Rare] = 99999,
				[Enum2.SkinRarity.Legendary] = 99999
			}
		}
	},
	Preview = {
		Time = 1,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 4771364114,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		Toy = { "Minigunner", "Rocketeer", "Soldier" }
	},
	Sounds = { Open = 5446308360, Drop = 5446308679, Tape = 5446309124 }
}