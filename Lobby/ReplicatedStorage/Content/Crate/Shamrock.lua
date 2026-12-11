local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Happy St. Patrick's Day! May the luck of the Irish be with you!",
	Animation = 130607026140311,
	Category = Enum2.CrateCategory.Event,
	Preview = {
		Time = 1.5,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 5501324337,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Price = { Type = Enum2.CurrencyType.Coins, Value = 5000 },
	Contents = {
		Shamrock = { "Warden", "Medic", "Cowboy" },
		["Pot Of Gold"] = { "Farm" },
		Leprechaun = { "Rocketeer" },
		Springtime = { "Engineer" },
		["Spring Time"] = { "Slasher", "Commander" }
	},
	Sounds = { Drop = 94898428288028 }
}