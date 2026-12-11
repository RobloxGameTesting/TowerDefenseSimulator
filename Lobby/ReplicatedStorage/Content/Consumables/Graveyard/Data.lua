local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Graveyard",
	Description = "Place a graveyard on the enemy's path. It spawns normal zombies for 5 seconds.",
	Rarity = Enum2.ConsumableRarity.Common,
	Icon = 125115827995656,
	Cost = 150,
	Cooldown = 30,
	PreGameCooldown = 50,
	RequiresCursor = true,
	LockedToPath = true,
	SingleUse = false,
	QueueType = Enum2.ConsumableQueue.PerPlayer,
	PlacementRadius = 25,
	PVP = true
}