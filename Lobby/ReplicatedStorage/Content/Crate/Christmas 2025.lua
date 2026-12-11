local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Merry Christmas 2025!",
	Animation = 106847929038450,
	Category = Enum2.CrateCategory.Event,
	MasterSound = 72497732438588,
	MusicName = "Winter 2020",
	Preview = {
		Time = 3,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 40,
		Icon = 130085105177760,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Price = { Type = Enum2.CurrencyType.Robux, Id = 3483496487, Value = 199 },
	Contents = {
		["Candy Cane"] = { "Commander" },
		["Jolly Tree"] = { "Trapper" },
		["Ice Soul"] = { "Archer" },
		Elf = { "Archer" },
		Festive = { "Mortar" },
		Xmas = { "Farm", "Rocketeer", "Minigunner", "Crook Boss" },
		Holiday = { "Commander", "Engineer", "Shotgunner" },
		Classic = { "Elf Camp" }
	}
}