local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "A mid-grade consumable crate, for those who need a little more punch!",
	Animation = 5177813223,
	Category = Enum2.CrateCategory.Consumables,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 750 },
	Preview = {
		Time = 1.15,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 18443277106,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Consumables = {
		Amount = 6,
		Rarities = {
			[Enum2.ConsumableRarity.Common] = 0.3,
			[Enum2.ConsumableRarity.Uncommon] = 0.375,
			[Enum2.ConsumableRarity.Rare] = 0.2,
			[Enum2.ConsumableRarity.Epic] = 0.1,
			[Enum2.ConsumableRarity.Legendary] = 0.025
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