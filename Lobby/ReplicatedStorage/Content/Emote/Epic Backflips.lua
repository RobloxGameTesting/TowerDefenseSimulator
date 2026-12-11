local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 500 },
	JumpPower = 0,
	WalkSpeed = 0,
	AnimationId = 5283115746,
	Description = "Round and round and round...",
	Creator = "painteduser",
	Icon = 5307812590
}