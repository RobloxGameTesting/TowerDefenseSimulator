local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Air-Strike",
	Description = "Calls in a quick AOE air-strike on a designated area. Drops 6 bombs that deal 200 damage each.",
	Rarity = Enum2.ConsumableRarity.Uncommon,
	Icon = 17448596007,
	RequiresCursor = true,
	LockedToPath = true,
	MaxUses = 4,
	CursorSize = 10,
	Cooldown = 30,
	PreGameCooldown = 30,
	CooldownType = Enum2.CooldownType.Instant
}