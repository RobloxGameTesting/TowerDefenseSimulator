local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Unholy storm",
	Description = "Releases a burning plague to all enemies for 25 seconds, dealing burn and poison damage over time while reducing enemy defense and speed.",
	Rarity = Enum2.ConsumableRarity.Epic,
	Icon = 117934574143583,
	RequiresCursor = true,
	LockedToPath = false,
	MaxUses = 3,
	Cooldown = 45,
	PreGameCooldown = 30,
	CooldownType = Enum2.CooldownType.Instant,
	Duration = 6
}