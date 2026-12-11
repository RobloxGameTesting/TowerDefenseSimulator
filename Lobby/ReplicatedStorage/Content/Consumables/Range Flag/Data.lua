local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Range Flag",
	Description = "Provides an AOE that boosts tower range by 20% for 45 seconds. (Does not stack with other range flags)",
	Rarity = Enum2.ConsumableRarity.Rare,
	Icon = 17438486690,
	Cooldown = 60,
	PreGameCooldown = 45,
	RequiresCursor = true,
	CursorSize = 32,
	MaxUses = 3,
	SingleUse = true,
	QueueType = Enum2.ConsumableQueue.None
}