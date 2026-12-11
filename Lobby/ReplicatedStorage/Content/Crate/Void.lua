local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Event skins for those who live in Hardcore mode. Unbox tactical looks for your roster!",
	Category = Enum2.CrateCategory.Default,
	MasterSound = 77222845514186,
	Animation = 71505417278309,
	Rarity = Enum2.SkinRarity.Rare,
	Preview = {
		Time = 3,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 18443277106,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Price = { Type = Enum2.CurrencyType.Gems, Value = 1000 },
	Contents = {
		["Void Altar"] = { "Farm" },
		Voidborne = { "Tesla" },
		Void = { "Accelerator", "Trapper" },
		Amalgamation = { "Warden" }
	}
}