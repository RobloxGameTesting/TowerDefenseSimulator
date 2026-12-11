local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "description goes here",
	Animation = 118228225564291,
	Category = Enum2.CrateCategory.Default,
	Price = { Type = Enum2.CurrencyType.Robux, Value = 101, Id = 3254385585 },
	Preview = {
		Time = 1.15,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 9011713759,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		["Alien Focus"] = { "Crook Boss" },
		["The Flea"] = { "Jester" },
		["The Beast"] = { "Jester" }
	},
	Sounds = { Unbox = 139411891713412 }
}