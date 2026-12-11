local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Happy Easter 2020!",
	Animation = 113740454584031,
	MasterSound = 120177820890065,
	MusicName = "Basic Crate",
	Category = Enum2.CrateCategory.Event,
	Preview = {
		Time = 1,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 4846840633,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		Bunny = {
			"Minigunner",
			"Pyromancer",
			"Commander",
			"Mortar",
			"Paintballer",
			"Ranger",
			"Scout",
			"Sniper",
			"Electroshocker",
			"Medic"
		}
	},
	Sounds = { Open = 5446308360, Drop = 5446308679, Tape = 5446309124 }
}