local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Health = 16500,
	HealthPerDifficulty = { SummerMedium = 10000, Molten = 15000 },
	Reward = 20000,
	RewardThreshold = 0.25,
	Speed = 2.25,
	MinSpawn = 3,
	MaxSpawn = 3,
	Cooldown = 12,
	Attributes = { Enum2.Modifier.FreezeImmune, Enum2.Modifier.FireImmune },
	EnemySpawns = {
		{ Chance = 100, Value = "Elite Molten" }
	},
	Weights = {
		{ Chance = 100, Value = Enum2.Modifier.MoltenCorpse }
	}
}