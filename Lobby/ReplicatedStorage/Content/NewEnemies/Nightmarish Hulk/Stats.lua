local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 5.5,
	HealthPerDifficulty = { Act2Easy = 2000, Act2 = 3000, Act3Easy = 2000, Act3 = 3000 },
	MaxHealth = 3000,
	RewardThreshold = 0.25,
	Reward = 4000,
	Defense = 50,
	Attributes = { Enum2.Modifier.StunImmune }
}