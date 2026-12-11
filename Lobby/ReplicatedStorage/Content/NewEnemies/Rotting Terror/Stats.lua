local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Speed = 2.5,
	RewardThreshold = 0.2,
	HealthPerDifficulty = { Act2Easy = 1000, Act2 = 2000, Act3Easy = 1500, Act3 = 3000 },
	MaxHealth = 2000,
	Defense = 50,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	Reward = 3000
}