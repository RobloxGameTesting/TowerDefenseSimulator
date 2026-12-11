local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 500 },
	JumpPower = 0,
	WalkSpeed = 0,
	AnimationId = 4823041629,
	Description = "FLEX THOSE MUSCLES!!!",
	Creator = "Shapic2",
	Icon = 5058721184
}