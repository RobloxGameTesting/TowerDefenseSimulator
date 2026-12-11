local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "With extra love! <3 (Legacy Skins)",
	Animation = 113740454584031,
	MasterSound = 120177820890065,
	MusicName = "Basic Crate",
	Category = Enum2.CrateCategory.Event,
	Preview = {
		Time = 1,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 5501324337,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		Valentines = { "Pyromancer", "Ranger", "Electroshocker", "Archer", "Medic" }
	},
	Sounds = { Open = 5446308360, Drop = 5446308679, Tape = 5446309124 }
}