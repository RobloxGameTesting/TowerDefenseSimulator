local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 250,
	Speed = 8.5,
	MaxHealth = 25000,
	Defense = 30,
	Reward = 35000,
	RewardThreshold = 0.25,
	Attributes = { Enum2.Modifier.StunImmune },
	Archived = true
}