local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Energy Drink",
	Description = "Apply Nimble modifier to the next 3 summoned enemies",
	Rarity = Enum2.ConsumableRarity.Common,
	Icon = 75633408869837,
	Cost = 1400,
	Cooldown = 50,
	PreGameCooldown = 50,
	RequiresCursor = false,
	SingleUse = false,
	QueueType = Enum2.ConsumableQueue.PerPlayer,
	PVP = true
}