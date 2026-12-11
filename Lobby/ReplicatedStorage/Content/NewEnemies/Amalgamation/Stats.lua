local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 150,
	Speed = 3,
	MaxHealth = 15000,
	Reward = 25000,
	RewardThreshold = 0.25,
	Attributes = { Enum2.Modifier.FreezeImmune },
	Archived = true,
	Removed = true
}