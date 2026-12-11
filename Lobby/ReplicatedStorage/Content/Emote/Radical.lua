local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 1500 },
	JumpPower = 0,
	WalkSpeed = 2,
	AnimationId = 5283135528,
	SoundId = 5283140469,
	Description = "That was rad dude!",
	Creator = "RostTyme",
	Icon = 5307804773
}