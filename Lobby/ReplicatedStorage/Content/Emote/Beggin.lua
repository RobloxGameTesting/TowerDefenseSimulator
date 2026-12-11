local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 1500 },
	JumpPower = 0,
	WalkSpeed = 0,
	SoundId = 9166995886,
	AnimationId = 5283105182,
	Description = "Day n' nite",
	Creator = "Falosaur",
	Icon = 5307817352
}