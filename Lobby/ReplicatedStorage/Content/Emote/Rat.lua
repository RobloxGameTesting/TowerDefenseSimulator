local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 2000 },
	JumpPower = 0,
	WalkSpeed = 0,
	AnimationId = 5624198451,
	Description = "Oh shoot, a rat!",
	Creator = "MRePotatoes",
	Icon = 5624215384
}