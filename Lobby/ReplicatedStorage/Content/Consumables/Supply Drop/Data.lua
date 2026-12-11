local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Supply Drop",
	Description = "Drops a supply crate that grants 1,000 cash.",
	Rarity = Enum2.ConsumableRarity.Uncommon,
	Icon = 17429548305,
	RequiresCursor = true,
	MaxUses = 3,
	Cooldown = 60,
	PreGameCooldown = 75,
	CooldownType = Enum2.CooldownType.Instant
}