local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Molotov",
	Description = "Throw a molotov grenade at a position that applies burn for 6 seconds",
	Rarity = Enum2.ConsumableRarity.Common,
	Icon = 17437703262,
	RequiresCursor = true,
	LockedToPath = false,
	MaxUses = 5,
	Cooldown = 25,
	PreGameCooldown = 15,
	CooldownType = Enum2.CooldownType.Instant
}