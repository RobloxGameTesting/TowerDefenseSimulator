local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Dive deep and double check your oxygen levels!",
	Animation = 73688056742869,
	Category = Enum2.CrateCategory.Default,
	MasterSound = 89573219782438,
	Rarity = Enum2.SkinRarity.Event,
	Preview = {
		Time = 3,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 20,
		Icon = 0,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Price = {
		{ Type = Enum2.CurrencyType.Coins, Value = 4500 },
		{ Type = Enum2.CurrencyType.Robux, Id = 3607787277 }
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
		["Scuba Ops"] = { "Hunter", "Brawler", "Pyromancer", "Engineer", "Shotgunner" }
	}
}