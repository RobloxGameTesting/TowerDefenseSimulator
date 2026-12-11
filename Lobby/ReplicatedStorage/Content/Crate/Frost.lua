local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "A chilling wind creeps into the room.",
	Animation = 6778622480,
	MusicName = "Frost Crate",
	Category = Enum2.CrateCategory.Event,
	Preview = {
		Time = 1,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 6778699919,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		Frost = { "Minigunner", "Pyromancer", "Commander", "Ranger", "Mortar" }
	},
	Sounds = { Drop = 5446304208, Open = 5446304444, Unlock = 5446303907 }
}