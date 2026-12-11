local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 15000,
	Speed = 0.9,
	MaxHealth = 450000,
	Reward = 750000,
	RewardThreshold = 0.01,
	Attributes = { Enum2.Modifier.Boss },
	Archived = true
}