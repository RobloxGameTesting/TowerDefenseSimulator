local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 2000 },
	JumpPower = 0,
	WalkSpeed = 0,
	AnimationId = 5283084044,
	SoundId = 9166993858,
	Description = "Keep it moving!",
	Creator = "RostTyme",
	Icon = 5307808353
}