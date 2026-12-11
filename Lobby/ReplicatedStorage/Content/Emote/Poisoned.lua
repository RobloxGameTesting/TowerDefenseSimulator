local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 500 },
	JumpPower = 0,
	WalkSpeed = 0,
	AnimationId = 15644304901,
	SoundId = 15644650056,
	Description = "Do you think this is easy?!",
	Creator = "STEALTH_NOVA",
	Icon = 5625252965
}