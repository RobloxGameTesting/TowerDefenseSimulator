local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Easter Egg",
	Description = "A special egg that grants a temporary buff to the tower it is used on.",
	Rarity = Enum2.ConsumableRarity.Uncommon,
	Icon = 115421293343588,
	Cooldown = 5,
	PreGameCooldown = 10,
	RequiresCursor = true,
	CursorSize = 10,
	MaxUses = 5,
	SingleUse = false,
	QueueType = Enum2.ConsumableQueue.None
}