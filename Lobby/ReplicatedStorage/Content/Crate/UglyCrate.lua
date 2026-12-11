local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "april fools!",
	Animation = 107931172800446,
	Category = Enum2.CrateCategory.Default,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 1 },
	Preview = {
		Time = 1.15,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 9011713759,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		PNG = { "Farm" }
	},
	Sounds = { Unbox = 91688977116039 }
}