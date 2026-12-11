local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "2024 Winter Consumable Crate",
	Animation = 5177813223,
	Category = Enum2.CrateCategory.Consumables,
	Icon = 134421854377930,
	Preview = {
		Time = 1.15,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Consumables = {
		Amount = 5,
		Rarities = {
			[Enum2.ConsumableRarity.Common] = 0.315,
			[Enum2.ConsumableRarity.Uncommon] = 0.375,
			[Enum2.ConsumableRarity.Rare] = 0.2,
			[Enum2.ConsumableRarity.Epic] = 0.1,
			[Enum2.ConsumableRarity.Legendary] = 0.01
		},
		Items = {
			"Festive Tree",
			"Fruit Cake",
			"Santa’s Air Strike",
			"Present Cluster Bomb",
			"Molten Monster",
			"Blizzard Bomb"
		}
	}
}