local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Blizzard Bomb",
	Description = "Creates an isolated blizzard inside of a radius for 30 seconds that slows and freezes enemies nearby.",
	Rarity = Enum2.ConsumableRarity.Epic,
	Icon = 17429537022,
	RequiresCursor = true,
	LockedToPath = true,
	MaxUses = 5,
	Cooldown = 20,
	PreGameCooldown = 10
}