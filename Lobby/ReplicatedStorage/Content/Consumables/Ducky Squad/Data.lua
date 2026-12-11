local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Ducky Squad",
	Description = "Send forth 5 explosive elemental duckies into battle!",
	Rarity = Enum2.ConsumableRarity.Epic,
	Icon = 100201829226448,
	RequiresCursor = false,
	MaxUses = 3,
	Cooldown = 30,
	PreGameCooldown = 30,
	QueueType = Enum2.ConsumableQueue.Global,
	SingleUse = true
}