local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 1200 },
	JumpPower = 0,
	WalkSpeed = 4,
	SoundId = 15124085270,
	AnimationId = 15124072486,
	Description = "Fast movin' talent!",
	Creator = "STEALTH_NOVA",
	Icon = 15185656312
}