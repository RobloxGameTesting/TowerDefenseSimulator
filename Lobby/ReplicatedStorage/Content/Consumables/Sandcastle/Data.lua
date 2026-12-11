local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Sandcastle Barricade",
	Description = "Place a temporary barricade with 1000 health. Gradually spawns crab units out of it.",
	Rarity = Enum2.ConsumableRarity.Uncommon,
	Icon = 99763208958892,
	RequiresCursor = true,
	LockedToPath = true,
	MaxUses = 4,
	SingleUse = true,
	Cooldown = 60,
	PreGameCooldown = 45,
	CooldownType = Enum2.CooldownType.Instant,
	QueueType = Enum2.ConsumableQueue.None
}