local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Holy Hand Grenade",
	Description = "An piece of dee-vine intervention.",
	Rarity = Enum2.ConsumableRarity.Exclusive,
	Icon = 110415073436604,
	RequiresCursor = true,
	LockedToPath = false,
	MaxUses = 2,
	Cooldown = 120,
	PreGameCooldown = 1,
	CooldownType = Enum2.CooldownType.Instant
}