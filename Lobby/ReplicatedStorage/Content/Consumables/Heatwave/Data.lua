local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Heat wave",
	Description = "Map-wide heatwave that burns and deals damage over time to all enemies for a short duration.",
	Rarity = Enum2.ConsumableRarity.Epic,
	Icon = 127887535288381,
	RequiresCursor = true,
	LockedToPath = false,
	MaxUses = 3,
	Cooldown = 30,
	PreGameCooldown = 30,
	CooldownType = Enum2.CooldownType.Instant,
	LifeTime = 6
}