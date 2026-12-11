local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 1500 },
	JumpPower = 0,
	WalkSpeed = 5,
	AnimationId = 5283057415,
	SoundId = 4583054488,
	Description = "This is embarassing. Turn the other way.",
	Creator = "Shapic2",
	Icon = 5307799220
}