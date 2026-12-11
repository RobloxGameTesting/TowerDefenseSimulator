local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Special delivery from the Arctic! (Skins by MidnightKrystal)",
	Animation = 12481844920,
	Category = Enum2.CrateCategory.Default,
	MusicName = "Frost Crate",
	Rarity = Enum2.SkinRarity.Rare,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 3000 },
	Daily = {
		CurrencyType = Enum2.CurrencyType.Coins,
		Prices = {
			Rarities = {
				[Enum2.SkinRarity.Common] = 3000,
				[Enum2.SkinRarity.Uncommon] = 3500,
				[Enum2.SkinRarity.Rare] = 4250,
				[Enum2.SkinRarity.Legendary] = 6000
			}
		}
	},
	Preview = {
		Time = 3,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 20,
		Icon = 5501324337,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		Stranded = { "Medic" },
		Silent = { "Sniper" },
		Brisk = { "Commander" },
		["Frost Hunter"] = { "Scout" },
		["Brave Soul"] = { "Sledger" },
		["Ice Witch"] = { "Accelerator" }
	},
	Sounds = {
		Drop = 5446304208,
		Open = 5446304444,
		Click = 9119720940,
		Thump = 5645906305,
		Unlock = 5446303907
	}
}