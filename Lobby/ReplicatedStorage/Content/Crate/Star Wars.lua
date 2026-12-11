local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "May the 4th be with you.",
	Animation = 97489603937502,
	Category = Enum2.CrateCategory.Default,
	DailyOnly = true,
	Daily = {
		CurrencyType = Enum2.CurrencyType.Coins,
		Prices = {
			Rarities = { [Enum2.SkinRarity.Rare] = 3000, [Enum2.SkinRarity.Legendary] = 5000 }
		}
	},
	Preview = {
		Time = 1.15,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 5853271555,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		Senator = { "Accelerator" },
		Vanquisher = { "Executioner" }
	}
}