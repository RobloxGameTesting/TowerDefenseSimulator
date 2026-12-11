local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Barricade",
	Description = "Place a temporary barricade with 300 health.",
	Rarity = Enum2.ConsumableRarity.Common,
	Icon = 17429541513,
	RequiresCursor = true,
	LockedToPath = true,
	MaxUses = 4,
	SingleUse = true,
	Cooldown = 30,
	PreGameCooldown = 10,
	CooldownType = Enum2.CooldownType.Instant,
	QueueType = Enum2.ConsumableQueue.None
}