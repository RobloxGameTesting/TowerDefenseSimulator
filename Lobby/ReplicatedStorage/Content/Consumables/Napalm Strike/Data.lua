local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Napalm Strike",
	Description = "Airstrike that leaves an AOE field around the designated spot, applying burn to enemies that pass through.",
	Rarity = Enum2.ConsumableRarity.Rare,
	Icon = 17448596749,
	RequiresCursor = true,
	MaxUses = 3,
	Cooldown = 40,
	PreGameCooldown = 30,
	CooldownType = Enum2.CooldownType.Instant
}