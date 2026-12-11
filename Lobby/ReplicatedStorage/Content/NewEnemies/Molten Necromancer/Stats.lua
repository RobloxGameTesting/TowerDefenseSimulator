local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Health = 900,
	HealthPerDifficulty = { SummerHard = 1500, Molten = 1750 },
	Speed = 3.5,
	SummonSpeed = 2.5,
	Reward = { Molten = 1250, SummerHard = 1000 },
	RewardThreshold = 0.5,
	Weights = {
		{ Chance = 30, Value = Enum2.Modifier.Hidden },
		{ Chance = 30, Value = Enum2.Modifier.Nimble },
		{ Chance = 40, Value = nil }
	},
	Attributes = {},
	MinSpawn = 2,
	MaxSpawn = 2,
	EnemySpawns = "Molten Demon",
	Cooldown = 12.5
}