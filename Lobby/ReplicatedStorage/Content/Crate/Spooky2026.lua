local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Hollow Crate",
	Description = "Hollow Crate for the 2026 Halloween event",
	Animation = 100675496979386,
	MasterSound = 97997436098609,
	Category = Enum2.CrateCategory.Robux,
	Rarity = Enum2.SkinRarity.Event,
	Preview = {
		Time = 3,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 30,
		CrateRotation = CFrame.Angles(0, 0.17453292519943295, 0)
	},
	Price = {
		{ Type = Enum2.CurrencyType.Robux, Id = 3721189891 }
	},
	Contents = {
		Spooky = { "Accelerator", "Tesla", "Medic", "Sledger", "Necromancer" },
		Vampire = { "Crook Boss" },
		Pumpkin = { "Jester" }
	}
}