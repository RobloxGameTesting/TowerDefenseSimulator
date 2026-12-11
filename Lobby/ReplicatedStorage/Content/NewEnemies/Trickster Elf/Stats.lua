local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local WeightTable = require(ReplicatedStorage.Shared.Modules.WeightTable)

local modifierWeights = {
	{ Chance = 100, Modifier = Enum2.Modifier.Aggro }
}

return {
	Scale = 1.65,
	DisplayName = "Jack Frost",
	Health = 45000,
	HealthPerDifficulty = { Fallen = 1000, SummerExperimental = 2500, Frost = 45000 },
	Speed = 3.25,
	Range = 50,
	Reward = 27000,
	RewardThreshold = 0.1,
	ExplosionRadius = 5,
	ProjectileVelocity = 40,
	AbilityCooldown = 9,
	RevealTime = 4,
	ModifiersWeightTable = WeightTable.new(modifierWeights),
	ModifierWeights = modifierWeights,
	ModifiersGiven = { Enum2.Modifier.StunImmune },
	Attributes = { Enum2.Modifier.Hidden },
	EnemyIgnoreList = { "Frost Ravager", "Frost Hunter", "Mega Frost Mystery" }
}