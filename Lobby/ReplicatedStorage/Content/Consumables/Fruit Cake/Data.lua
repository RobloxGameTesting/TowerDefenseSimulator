local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Fruit Cake",
	Description = "A hearty fruit cake that Restores a total of 50 HP over 10 seconds",
	Rarity = Enum2.ConsumableRarity.Common,
	Icon = 124065875200929,
	RequiresClick = true,
	MaxUses = 2,
	Cooldown = 10,
	PreGameCooldown = 20,
	SingleUse = true,
	CooldownType = Enum2.CooldownType.Instant,
	QueueType = Enum2.ConsumableQueue.None
}