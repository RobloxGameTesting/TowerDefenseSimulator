local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "All Content Creators!",
	Animation = 5177813223,
	Category = Enum2.CrateCategory.Default,
	DailyOnly = true,
	Daily = {
		CurrencyType = Enum2.CurrencyType.Coins,
		Prices = {
			Rarities = {
				[Enum2.SkinRarity.Common] = 3000,
				[Enum2.SkinRarity.Uncommon] = 3000,
				[Enum2.SkinRarity.Rare] = 3000,
				[Enum2.SkinRarity.Legendary] = 4500,
				[Enum2.SkinRarity.Event] = 4500,
				[Enum2.SkinRarity.Exclusive] = 4500
			},
			Skins = { Jordan = 3232 }
		}
	},
	Weights = {
		[Enum2.SkinRarity.Common] = 1,
		[Enum2.SkinRarity.Uncommon] = 1,
		[Enum2.SkinRarity.Rare] = 1,
		[Enum2.SkinRarity.Legendary] = 1,
		[Enum2.SkinRarity.Exclusive] = 1,
		[Enum2.SkinRarity.Exclusive] = 1
	},
	Preview = {
		Time = 3,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 30,
		Icon = 5501324337,
		CrateRotation = CFrame.Angles(0, 0.17453292519943295, 0)
	},
	Contents = {
		Megalodon = { "Cowboy" },
		Corso = { "Crook Boss" },
		Eggrypted = { "Commander" },
		Wikia = { "Engineer" },
		Propellars = { "Ranger" },
		Sweaking = { "Minigunner" },
		Elite = { "Accelerator" },
		Isaac = { "Warden" },
		Dank = { "Accelerator" },
		["5ouls"] = { "Ranger" },
		DraxRex = { "Engineer" },
		Jordan = { "Brawler" }
	}
}