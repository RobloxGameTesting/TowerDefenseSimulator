local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 1250 },
	JumpPower = 0,
	WalkSpeed = 0,
	AnimationId = 5188434591,
	SoundId = 4634656670,
	Description = "Show them how it's done.",
	Creator = "AltiWyre",
	Icon = 5307813619
}