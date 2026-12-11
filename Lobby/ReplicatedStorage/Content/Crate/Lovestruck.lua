local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "2025 Valentines Skins",
	Animation = 97618713408812,
	Category = Enum2.CrateCategory.Event,
	Daily = {
		CurrencyType = Enum2.CurrencyType.Coins,
		Prices = {
			Rarities = {
				[Enum2.SkinRarity.Common] = 4000,
				[Enum2.SkinRarity.Uncommon] = 4500,
				[Enum2.SkinRarity.Rare] = 5500,
				[Enum2.SkinRarity.Legendary] = 7000
			}
		}
	},
	Weights = {
		[Enum2.SkinRarity.Uncommon] = 3,
		[Enum2.SkinRarity.Rare] = 1.5,
		[Enum2.SkinRarity.Legendary] = 0.5
	},
	Preview = {
		Time = 2.12,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 9011713759,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		Lovestriker = { "Rocketeer", "Brawler" },
		Chocolatier = { "Sledger", "Militant" },
		Heartbreak = { "Engineer", "Jester", "Executioner" },
		Valentines = {
			"Commander",
			"Sniper",
			"Scout",
			"Soldier",
			"Cowboy",
			"Archer",
			"Ranger",
			"Electroshocker"
		},
		Cupid = { "Crook Boss", "Accelerator" }
	},
	Sounds = { Unbox = 83143085217525 }
}