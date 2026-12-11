local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Health = 2750,
	HealthPerDifficulty = { SummerHard = 3000 },
	Speed = 2,
	Defense = 30,
	Reward = { Molten = 4000, SummerHard = 2000 },
	Scale = 1.2,
	RewardThreshold = 0.5,
	Attributes = { Enum2.Modifier.StunImmune }
}