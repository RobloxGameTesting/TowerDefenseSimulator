local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Grenade",
	Description = "Throw a grenade at a position that deals 125 damage.",
	Rarity = Enum2.ConsumableRarity.Common,
	Icon = 17429533728,
	RequiresCursor = true,
	LockedToPath = false,
	MaxUses = 6,
	Cooldown = 20,
	PreGameCooldown = 10,
	CooldownType = Enum2.CooldownType.Instant
}