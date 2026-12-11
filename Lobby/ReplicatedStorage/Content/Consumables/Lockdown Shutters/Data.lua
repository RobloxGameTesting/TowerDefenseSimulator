local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Lockdown Shutters",
	Description = "Place lockdown shutters on your team's path and become immune to damage for 2 seconds.",
	Rarity = Enum2.ConsumableRarity.Common,
	Icon = 90821033529022,
	Cost = 750,
	Cooldown = 30,
	PreGameCooldown = 60,
	RequiresCursor = true,
	LockedToPath = true,
	PlacementRadius = 25,
	PVPUsedOnOwnTeam = true,
	SingleUse = false,
	QueueType = Enum2.ConsumableQueue.PerPlayer,
	PVP = true
}