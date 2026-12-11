local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "🏴‍☠️ Arghhhhhhh! ",
	Animation = 14317097315,
	Category = Enum2.CrateCategory.Default,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 3500 },
	Rarity = Enum2.SkinRarity.Rare,
	Daily = {
		CurrencyType = Enum2.CurrencyType.Coins,
		Prices = {
			Rarities = {
				[Enum2.SkinRarity.Common] = 3500,
				[Enum2.SkinRarity.Uncommon] = 4000,
				[Enum2.SkinRarity.Rare] = 5000,
				[Enum2.SkinRarity.Legendary] = 7000
			}
		}
	},
	Preview = {
		Time = 2,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 20,
		Icon = 5501324337,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		Pirate = {
			"Demoman",
			"Commando",
			"Commander",
			"Farm",
			"Mortar",
			"Hunter",
			"Crook Boss",
			"Warden",
			"Gladiator",
			"EvolvedOperator",
			"Militant",
			"Military Base",
			"Spotlight Tech",
			"Slasher"
		},
		Tiderunner = { "Rocketeer" },
		Eyecatcher = { "Warlock" }
	},
	Sounds = { Unbox = 14317111185 }
}