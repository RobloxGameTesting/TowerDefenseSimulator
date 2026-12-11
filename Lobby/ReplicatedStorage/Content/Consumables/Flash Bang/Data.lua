local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Flash Bang",
	Description = "Throws a flashbang on the designated area that stuns enemies for 5 seconds.",
	Rarity = Enum2.ConsumableRarity.Common,
	Icon = 17430416205,
	RequiresCursor = true,
	MaxUses = 5,
	Cooldown = 5,
	PreGameCooldown = 5,
	CooldownType = Enum2.CooldownType.Instant
}