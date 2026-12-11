local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Protein Shake",
	Description = "Apply Bloated modifier to the next 3 summoned enemies",
	Rarity = Enum2.ConsumableRarity.Common,
	Icon = 89879347446202,
	Cost = 1000,
	Cooldown = 45,
	PreGameCooldown = 45,
	RequiresCursor = false,
	SingleUse = false,
	QueueType = Enum2.ConsumableQueue.PerPlayer,
	PVP = true
}