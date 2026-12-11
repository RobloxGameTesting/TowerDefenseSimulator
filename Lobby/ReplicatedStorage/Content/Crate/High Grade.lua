local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "A high-grade consumable crate, HANDLE WITH CAUTION!",
	Animation = 5177813223,
	Category = Enum2.CrateCategory.Consumables,
	Price = { Type = Enum2.CurrencyType.Robux, Id = 1826105274, Value = 50 },
	Preview = {
		Time = 1.15,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 18443277591,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Consumables = {
		Amount = 8,
		Rarities = {
			[Enum2.ConsumableRarity.Common] = 0,
			[Enum2.ConsumableRarity.Uncommon] = 0,
			[Enum2.ConsumableRarity.Rare] = 0.65,
			[Enum2.ConsumableRarity.Epic] = 0.3,
			[Enum2.ConsumableRarity.Legendary] = 0.05
		},
		Items = {
			"AirStrike",
			"Barricade",
			"Blizzard Bomb",
			"Cooldown Flag",
			"Damage Flag",
			"Range Flag",
			"Flash Bang",
			"Grenade",
			"Molotov",
			"Napalm Strike",
			"Nuke",
			"Supply Drop",
			"UAV",
			"Pumpkin Bomb",
			"Turkey Leg",
			"Sugar Rush",
			"Unholy Storm",
			"Necromancer's Tome"
		}
	}
}