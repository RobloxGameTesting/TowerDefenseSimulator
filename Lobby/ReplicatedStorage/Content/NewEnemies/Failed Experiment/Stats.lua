local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	Health = 2500,
	Defense = 50,
	HealthPerDifficulty = { Intermediate = 9000, PVP_midRanks = 4000, SummerMedium = 3000 },
	RewardThreshold = 0.33,
	Reward = 12000,
	Attributes = { Enum2.Modifier.StunImmune }
}