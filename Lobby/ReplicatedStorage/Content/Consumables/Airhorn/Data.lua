local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Airhorn",
	Description = "Apply Aggro modifier to the next 2 summoned enemies.",
	Rarity = Enum2.ConsumableRarity.Common,
	Icon = 78401209212509,
	Cost = 400,
	Cooldown = 50,
	PreGameCooldown = 60,
	RequiresCursor = false,
	SingleUse = false,
	QueueType = Enum2.ConsumableQueue.PerPlayer,
	PVP = true
}