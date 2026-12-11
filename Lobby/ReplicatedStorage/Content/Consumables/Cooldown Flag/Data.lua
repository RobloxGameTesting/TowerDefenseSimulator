local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Fire Rate Flag",
	Description = "Provides an AOE that boosts tower fire rate by 20% for 45 seconds. (Does not stack with other fire rate flags)",
	Rarity = Enum2.ConsumableRarity.Rare,
	Icon = 17438487774,
	RequiresCursor = true,
	CursorSize = 32,
	Cooldown = 60,
	PreGameCooldown = 45,
	MaxUses = 3,
	SingleUse = true,
	QueueType = Enum2.ConsumableQueue.None
}