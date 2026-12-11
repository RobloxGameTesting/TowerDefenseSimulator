local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 1500 },
	JumpPower = 0,
	WalkSpeed = 0,
	AnimationId = 4823075753,
	SoundId = 4834782022,
	Description = "I know when that hotline bling, that can only mean one thing.",
	Creator = "Falosaur",
	Icon = 5069650260
}