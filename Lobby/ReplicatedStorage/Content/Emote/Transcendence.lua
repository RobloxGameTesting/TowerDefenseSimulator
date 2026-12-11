local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 1000 },
	JumpPower = 0,
	WalkSpeed = 0,
	AnimationId = 5624261112,
	SoundId = 9166996324,
	Description = "Transcend reality",
	Creator = "BelowNatural",
	Icon = 5624291950
}