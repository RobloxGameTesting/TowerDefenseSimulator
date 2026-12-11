local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Ahahahaha... HAPPY HALLOWEEN!",
	Animation = 5797449936,
	MusicName = "Pumpkin Crate",
	Category = Enum2.CrateCategory.Event,
	Preview = {
		Time = 1,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 5902698900,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		Pumpkin = { "Minigunner", "Ace Pilot", "Gladiator", "Rocketeer", "Cowboy", "Militant" }
	},
	Sounds = {
		Drop = 5446304208,
		Open = 5446304444,
		Fling = 5446304771,
		Unlock = 5446303907,
		Crack = 131144461
	}
}