local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	MaxHealth = 9000,
	HealthPerDifficulty = { PVP_midRanks = 4000, SummerHard = 1800, Molten = 9000 },
	Speed = 5,
	Defense = 25,
	Reward = { PVP_midRanks = 6000, SummerHard = 1800, Molten = 15000 },
	RewardThreshold = 0.5,
	Scale = 1.2,
	Attributes = { Enum2.Modifier.MoltenCorpse }
}