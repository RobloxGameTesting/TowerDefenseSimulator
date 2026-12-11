local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Lunar New Year Skins!",
	Animation = 94994855827109,
	Category = Enum2.CrateCategory.Default,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 5000 },
	Daily = {
		CurrencyType = Enum2.CurrencyType.Coins,
		Prices = {
			Rarities = {
				[Enum2.SkinRarity.Common] = 5000,
				[Enum2.SkinRarity.Uncommon] = 5000,
				[Enum2.SkinRarity.Rare] = 5000,
				[Enum2.SkinRarity.Legendary] = 5000,
				[Enum2.SkinRarity.Golden] = 5000
			}
		}
	},
	Preview = {
		Time = 1.15,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 9011713759,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		Lunar = { "Harvester", "Rocketeer", "Hallow Punk" },
		Horse = { "Brawler" },
		Tiger = { "Warlock" },
		Ox = { "Minigunner" }
	},
	Sounds = { Main = 86213087575469 }
}