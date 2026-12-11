local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 650 },
	JumpPower = 0,
	WalkSpeed = 4,
	AnimationId = 5159943621,
	SoundId = 9166993097,
	Description = "Peace and tranquility is all I need.",
	Creator = "MRePotatoes",
	Icon = "5307801926"
}