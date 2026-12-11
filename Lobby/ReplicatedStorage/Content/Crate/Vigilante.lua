local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Bring justice to Cyber City!",
	Animation = 13840936181,
	MusicName = "Vigilante Crate",
	Category = Enum2.CrateCategory.Default,
	Rarity = Enum2.SkinRarity.Rare,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 3500 },
	Daily = {
		CurrencyType = Enum2.CurrencyType.Coins,
		Prices = {
			Rarities = {
				[Enum2.SkinRarity.Common] = 99999,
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
		Vigilante = {
			"Accelerator",
			"Shotgunner",
			"Electroshocker",
			"Gladiator",
			"Pyromancer",
			"Mortar",
			"Commander"
		}
	},
	Sounds = { Score = 14317109714 }
}