local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Love to all! <3",
	Animation = 120829054517056,
	Category = Enum2.CrateCategory.Event,
	Preview = {
		Time = 1,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 5501324337,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Price = { Type = Enum2.CurrencyType.Coins, Value = 4500 },
	Contents = {
		Valentines = { "Mortar", "Scout", "Sniper", "Soldier", "Cowboy", "Commander" },
		Chocolatier = { "Elf Camp", "Trapper", "Minigunner", "Militant" },
		["Second Chance"] = { "Medic" },
		Lovestriker = { "Electroshocker" },
		Cupid = { "Crook Boss", "Accelerator" },
		Heartbreak = { "Engineer" }
	},
	Sounds = { Drop = 120247581469654 }
}