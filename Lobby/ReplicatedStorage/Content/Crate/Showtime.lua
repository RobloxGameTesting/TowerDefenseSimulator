local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "It's showtime!",
	Animation = 135214947460200,
	Category = Enum2.CrateCategory.Default,
	MasterSound = 107001751223997,
	MusicName = "2025_Phase1",
	Preview = {
		Time = 3,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 40,
		Icon = 130085105177760,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Price = { Type = Enum2.CurrencyType.Robux, Id = 3483496245, Value = 199 },
	Contents = {
		Actor = { "Assassin" },
		Cinema = { "Farm" },
		Inventor = { "Firework Technician" },
		Rockstar = { "Warlock" },
		Director = { "Commander" },
		Bartender = { "Medic" },
		["Fire Breather"] = { "Pyromancer" },
		Magician = { "Accelerator" },
		Victorian = { "Crook Boss" },
		Trumpeter = { "Shotgunner" },
		Trombone = { "Rocketeer" },
		["Camera Operator"] = { "Hacker" }
	}
}