local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Sun & Moon Crate",
	Description = "2026 Halloween Crate",
	Animation = 116262436930382,
	MasterSound = 72399020166275,
	Category = Enum2.CrateCategory.Robux,
	Rarity = Enum2.SkinRarity.Event,
	Preview = {
		Time = 3,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 30,
		CrateRotation = CFrame.Angles(0, 0.17453292519943295, 0),
		Icon = 118017275213961
	},
	Price = {
		{ Type = Enum2.CurrencyType.Robux, Id = 3717388263 }
	},
	SkinDisplayNames = { Moon = "Solar", Solar = "Sun", Eclipse = "Eclipse", Lunar = "Moon" },
	Contents = {
		Solar = { "Rocketeer", "Spotlight Tech", "Accelerator", "Brawler" },
		Eclipse = { "Gladiator" },
		Lunar = { "Frost Blaster" }
	}
}