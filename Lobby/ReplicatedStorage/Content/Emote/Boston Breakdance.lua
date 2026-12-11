local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 650 },
	JumpPower = 0,
	WalkSpeed = 0,
	AnimationId = 5624225147,
	Description = "Boom!! I am a dance machine!",
	Creator = "RostTyme",
	Icon = 5624228898
}