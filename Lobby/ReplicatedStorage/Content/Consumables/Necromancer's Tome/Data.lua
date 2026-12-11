local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Necromancer's Tome",
	Description = "For the next 10 seconds any enemy killed spawns one of Necromancer's units at random.",
	Rarity = Enum2.ConsumableRarity.Epic,
	Icon = 138905785270725,
	RequiresCursor = true,
	LockedToPath = false,
	MaxUses = 2,
	Cooldown = 60,
	PreGameCooldown = 45,
	CooldownType = Enum2.CooldownType.Instant,
	Duration = 10
}