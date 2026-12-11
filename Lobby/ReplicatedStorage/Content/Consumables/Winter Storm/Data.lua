local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Winter Storm",
	Description = "Releases a wave of cold air across the entire map slowing all enemies, applying a defense debuff, and dealing damage over-time",
	Rarity = Enum2.ConsumableRarity.Exclusive,
	Icon = 7610093373,
	RequiresCursor = false,
	QueueType = Enum2.ConsumableQueue.Global,
	SingleUse = true
}