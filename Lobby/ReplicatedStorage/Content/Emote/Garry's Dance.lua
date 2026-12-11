local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 1000 },
	JumpPower = 0,
	WalkSpeed = 0,
	SoundId = 9166993681,
	AnimationId = 4846912064,
	Description = "Gmod lol",
	Creator = "MRePotatoes",
	Icon = 5307809800
}