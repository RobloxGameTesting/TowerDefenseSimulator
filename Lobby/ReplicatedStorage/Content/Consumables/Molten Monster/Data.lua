local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Molten Monster",
	Description = "RELEASE THE BEAST!",
	Rarity = Enum2.ConsumableRarity.Legendary,
	Icon = 95120437798143,
	RequiresCursor = false,
	MaxUses = 1,
	QueueType = Enum2.ConsumableQueue.Global,
	SingleUse = true
}