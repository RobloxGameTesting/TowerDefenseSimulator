local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Health = 10000,
	HealthPerDifficulty = { Badlands = 5000, SummerHard = 7500, Molten = 17500 },
	Speed = 3.5,
	GasLifetime = 15,
	ExplosionRadius = 12,
	HealPerTick = 1,
	HealTickRate = 0.5,
	Fatigue = 70,
	RangeReduction = 20,
	DebuffDuration = 10,
	Thresholds = { 2 / 3, 1 / 3 },
	Reward = { Badlands = 5000, SummerHard = 7500, Trial = 7500, Molten = 17500 },
	RewardThreshold = 0.5,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	Scale = 1.3
}