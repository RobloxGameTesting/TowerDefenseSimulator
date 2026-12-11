local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 800 },
	JumpPower = 0,
	WalkSpeed = 0,
	AnimationId = 4846942225,
	SoundId = 9166992777,
	Description = "Power!",
	Creator = "AltiWyre",
	Icon = 4820711723
}