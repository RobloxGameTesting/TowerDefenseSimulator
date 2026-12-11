local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "UAV",
	Description = "Gives all towers hidden and flight detection. Also increases the range of each tower by 30%.",
	Rarity = Enum2.ConsumableRarity.Uncommon,
	Icon = 17448597451,
	RequiresCursor = false,
	MaxUses = 4,
	Price = { Type = Enum2.CurrencyType.Coins, Value = 50 },
	Cooldown = 50,
	PreGameCooldown = 40,
	QueueType = Enum2.ConsumableQueue.Global,
	SingleUse = true
}