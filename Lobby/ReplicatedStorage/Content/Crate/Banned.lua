local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Banned!",
	Animation = 12481844920,
	Category = Enum2.CrateCategory.Default,
	MasterSound = 108223804753295,
	MusicName = "2025 Halloween Live Event",
	Preview = {
		Time = 3,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 20,
		Icon = 130085105177760,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		Banned = { "Scout", "Electroshocker", "Trapper", "Brawler", "Ranger", "Pyromancer" }
	}
}