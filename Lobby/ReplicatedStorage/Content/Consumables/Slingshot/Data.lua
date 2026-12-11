local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Slingshot",
	Description = "Deal 10 direct damage to opponent team's health.",
	Rarity = Enum2.ConsumableRarity.Common,
	Icon = 140044103869004,
	Cost = 1000,
	Cooldown = 75,
	PreGameCooldown = 45,
	RequiresCursor = false,
	SingleUse = false,
	QueueType = Enum2.ConsumableQueue.PerPlayer,
	PVP = true
}