local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Present Cluster Bomb",
	Description = "An explosive present that releases a cluster of explosives. (May also stun towers in the blast radius)",
	Rarity = Enum2.ConsumableRarity.Uncommon,
	Icon = 139414922355803,
	RequiresCursor = true,
	MaxUses = 4,
	Cooldown = 60,
	PreGameCooldown = 0,
	CooldownType = Enum2.CooldownType.Instant
}