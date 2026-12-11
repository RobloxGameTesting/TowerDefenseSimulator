local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 2500 },
	JumpPower = 0,
	WalkSpeed = 0,
	AnimationId = 4830267269,
	SoundId = 4678640322,
	Description = "'Cause this is thriller, thriller night",
	Creator = "RostTyme",
	Icon = 5307800783
}