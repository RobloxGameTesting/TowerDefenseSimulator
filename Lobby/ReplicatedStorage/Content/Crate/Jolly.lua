local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Happy Holidays!",
	Animation = 12481037656,
	Category = Enum2.CrateCategory.Event,
	MusicName = "Winter 2020",
	Daily = {
		CurrencyType = Enum2.CurrencyType.Coins,
		Prices = {
			Rarities = {
				[Enum2.SkinRarity.Common] = 5000,
				[Enum2.SkinRarity.Uncommon] = 5000,
				[Enum2.SkinRarity.Rare] = 5000,
				[Enum2.SkinRarity.Legendary] = 5000,
				[Enum2.SkinRarity.Event] = 5000,
				[Enum2.SkinRarity.Exclusive] = 5000
			}
		}
	},
	Weights = {
		[Enum2.SkinRarity.Common] = 1,
		[Enum2.SkinRarity.Uncommon] = 2,
		[Enum2.SkinRarity.Rare] = 3,
		[Enum2.SkinRarity.Legendary] = 4,
		[Enum2.SkinRarity.Exclusive] = 5,
		[Enum2.SkinRarity.Exclusive] = 6
	},
	Preview = {
		Time = 3,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 30,
		Icon = 5501324337,
		CrateRotation = CFrame.Angles(0, 0.17453292519943295, 0)
	},
	Contents = {
		Holiday = {
			"Scout",
			"Soldier",
			"Shotgunner",
			"Crook Boss",
			"Cowboy",
			"Minigunner",
			"Commander",
			"Engineer"
		},
		Xmas = { "Minigunner", "Farm" }
	},
	Sounds = { Drop = 5446304208, Open = 5446304444, Fling = 5446304771, Unlock = 5446303907 }
}