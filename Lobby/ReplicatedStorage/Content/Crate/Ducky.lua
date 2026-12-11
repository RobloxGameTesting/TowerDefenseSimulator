local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Quack! Duck skins introduced in the 2022 'Duck Hunting' season.",
	Animation = 13405544314,
	Category = Enum2.CrateCategory.Default,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 3000 },
	Daily = {
		CurrencyType = Enum2.CurrencyType.Coins,
		Prices = {
			Rarities = {
				[Enum2.SkinRarity.Common] = 3000,
				[Enum2.SkinRarity.Uncommon] = 3500,
				[Enum2.SkinRarity.Rare] = 4000,
				[Enum2.SkinRarity.Legendary] = 4500
			}
		}
	},
	Preview = {
		Time = 1.4,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 10,
		Icon = 5501324337,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		Ducky = {
			"Scout",
			"Sniper",
			"Soldier",
			"Hunter",
			"Shotgunner",
			"Militant",
			"Minigunner",
			"Commander",
			"Farm",
			"Engineer",
			"Warden",
			"Accelerator",
			"Cowboy",
			"Electroshocker",
			"Mortar"
		}
	},
	Sounds = { Drop = 5446304208, Open = 5446304444, Quack = 5681935637 }
}