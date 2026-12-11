local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "The world's deadliest mercenaries are available for hire!.. for a hefty price!",
	Animation = 15686451319,
	Category = Enum2.CrateCategory.Robux,
	MasterSound = 15689195168,
	MusicName = "Metaverse",
	Rarity = Enum2.SkinRarity.Legendary,
	Price = { Type = Enum2.CurrencyType.Robux, Id = 1708992019, Value = 200 },
	Preview = {
		Time = 0.866,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 20,
		Icon = 5501324337,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Daily = {
		CurrencyType = Enum2.CurrencyType.Robux,
		Prices = {
			Rarities = {
				[Enum2.SkinRarity.Common] = 3709097829,
				[Enum2.SkinRarity.Uncommon] = 3709099203,
				[Enum2.SkinRarity.Rare] = 3709099092,
				[Enum2.SkinRarity.Legendary] = 3709098616
			},
			Skins = {
				["Minigunner/Phantom"] = 3738808274,
				["Sledger/Phantom"] = 3738808277,
				["Ranger/Phantom"] = 3738808283,
				["Commander/Phantom"] = 3738808288,
				["Gladiator/Phantom"] = 3738808292,
				["Shotgunner/Phantom"] = 3738808294,
				["Engineer/Phantom"] = 3738808298,
				["Scout/Phantom"] = 3738808306,
				["Toxic Gunner/Phantom"] = 3738808310
			}
		}
	},
	Contents = {
		Phantom = {
			"Minigunner",
			"Sledger",
			"Ranger",
			"Commander",
			"Gladiator",
			"Shotgunner",
			"Engineer",
			"Scout",
			"Toxic Gunner"
		}
	}
}