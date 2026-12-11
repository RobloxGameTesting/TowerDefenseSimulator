local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Nuke",
	Description = "Drop a single high power bomb on a designated area. Deals 75,000 damage at the impact point.",
	Rarity = Enum2.ConsumableRarity.Legendary,
	Icon = 17430415569,
	RequiresCursor = true,
	MaxUses = 1,
	QueueType = Enum2.ConsumableQueue.Global,
	SingleUse = true
}