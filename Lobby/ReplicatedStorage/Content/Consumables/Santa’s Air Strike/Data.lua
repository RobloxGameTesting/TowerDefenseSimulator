local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Santa’s Air Strike",
	Description = "Airstrike that leaves an AOE field around the designated spot, applying freeze to enemies that pass through.",
	Rarity = Enum2.ConsumableRarity.Rare,
	Icon = 136180382135048,
	RequiresCursor = true,
	MaxUses = 4,
	Cooldown = 30,
	PreGameCooldown = 30,
	CooldownType = Enum2.CooldownType.Instant
}