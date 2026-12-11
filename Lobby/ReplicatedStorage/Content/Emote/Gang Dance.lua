local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 5000 },
	JumpPower = 0,
	WalkSpeed = 0,
	AnimationId = 4829510994,
	SoundId = 9166994018,
	Description = "Epic joe reference!",
	Creator = "RostTyme",
	Icon = 5307810974
}