local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "I don't like the sand...",
	DisplayName = "Beach",
	Animation = 132816989353207,
	Category = Enum2.CrateCategory.Default,
	MasterSound = 106238927215204,
	Rarity = Enum2.SkinRarity.Event,
	Price = {
		{ Type = Enum2.CurrencyType.Coins, Value = 4500 },
		{ Type = Enum2.CurrencyType.Robux, Id = 3607787252 }
	},
	Daily = {
		CurrencyType = Enum2.CurrencyType.Coins,
		Prices = {
			Rarities = {
				[Enum2.SkinRarity.Common] = 4500,
				[Enum2.SkinRarity.Uncommon] = 5250,
				[Enum2.SkinRarity.Rare] = 6500,
				[Enum2.SkinRarity.Legendary] = 10000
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
		Abyssal = { "EvolvedEnforcer" },
		Aquatic = { "Ranger" },
		Axolotl = { "Ranger" },
		Anemone = { "Slime Trooper" },
		Beach = {
			"Accelerator",
			"Electroshocker",
			"Medic",
			"Ranger",
			"Brawler",
			"Soldier",
			"Rocketeer",
			"Mortar",
			"Demoman"
		},
		["Coconut Lover"] = { "Trapper" },
		["Coral Princess"] = { "Saboteur" },
		["Ice Cream"] = { "Military Base" },
		["Pool Day"] = { "Hacker", "Crook Boss" },
		["Popsicle Vendor"] = { "Farm" },
		Seal = { "Commander" },
		["Surfs Up"] = { "Warlock" }
	}
}