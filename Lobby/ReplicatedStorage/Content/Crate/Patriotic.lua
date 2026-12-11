local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "What's a kilometer?",
	Category = Enum2.CrateCategory.Default,
	MasterSound = 80320707376170,
	Animation = 116262436930382,
	Rarity = Enum2.SkinRarity.Event,
	Preview = {
		Time = 3,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 70986816701531,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Price = {
		{ Type = Enum2.CurrencyType.Coins, Value = 4500 },
		{ Type = Enum2.CurrencyType.Robux, Id = 3607787160 }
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
	Contents = {
		Patriotic = { "Warden", "Cowboy", "Soldier", "Pursuit", "Commander" },
		["Base 1776"] = { "Military Base" }
	}
}