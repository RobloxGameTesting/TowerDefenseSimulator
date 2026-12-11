local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Festive Tree",
	Description = "A jolly tree dressed up for the Holidays! Reduces tower stuns by 30% for 45 seconds.",
	Rarity = Enum2.ConsumableRarity.Rare,
	Icon = 132155797622156,
	Cooldown = 60,
	PreGameCooldown = 0,
	RequiresCursor = true,
	ConstrainToGround = false,
	CursorSize = 0,
	MaxUses = 3,
	SingleUse = true,
	QueueType = Enum2.ConsumableQueue.None
}