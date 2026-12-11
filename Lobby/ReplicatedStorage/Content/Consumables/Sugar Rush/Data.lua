local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Sugar Rush",
	Description = "A chocolate bar that increases the fire rate of all your towers but causes them to have a sugar crash shortly after.",
	Rarity = Enum2.ConsumableRarity.Rare,
	Icon = 114595010548022,
	RequiresClick = true,
	MaxUses = 3,
	Cooldown = 45,
	PreGameCooldown = 30,
	SingleUse = true,
	CooldownType = Enum2.CooldownType.Post,
	QueueType = Enum2.ConsumableQueue.None
}