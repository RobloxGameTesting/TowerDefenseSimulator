local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Damage Flag",
	Description = "Provides an AOE that boosts tower damage by 20% for 45 seconds. (Does not stack with other damage flags)",
	Rarity = Enum2.ConsumableRarity.Rare,
	Icon = 17438486138,
	Cooldown = 60,
	PreGameCooldown = 45,
	RequiresCursor = true,
	CursorSize = 32,
	MaxUses = 3,
	SingleUse = true,
	QueueType = Enum2.ConsumableQueue.None
}