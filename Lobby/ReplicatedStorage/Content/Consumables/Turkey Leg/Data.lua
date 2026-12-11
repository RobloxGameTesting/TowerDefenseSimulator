local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Turkey Leg",
	Description = "Celebrate the Fall season with a delicious turkey leg! It also heals you for 100 HP.",
	Rarity = Enum2.ConsumableRarity.Common,
	Icon = 128078447476652,
	RequiresClick = true,
	MaxUses = 4,
	Cooldown = 60,
	PreGameCooldown = 10,
	SingleUse = true,
	CooldownType = Enum2.CooldownType.Instant,
	QueueType = Enum2.ConsumableQueue.None
}