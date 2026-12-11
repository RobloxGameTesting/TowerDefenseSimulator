local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 750 },
	JumpPower = 0,
	WalkSpeed = 4,
	AnimationId = 5624133205,
	Description = "Assert dominance.",
	Creator = "BelowNatural",
	Icon = 5624146345
}