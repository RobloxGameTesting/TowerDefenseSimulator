local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local WeightTable = require(ReplicatedStorage.Shared.Modules.WeightTable)

local modifierWeights = {
	{ Chance = 50, Modifier = Enum2.Modifier.Bloated },
	{ Chance = 50, Modifier = Enum2.Modifier.Nimble }
}

return {
	DisplayName = "Mutagenic Blight",
	Health = 10000,
	HealthPerDifficulty = { Act3 = 2500, Act3Easy = 1250 },
	Speed = 2,
	Range = 24,
	Reward = 5500,
	Defense = 50,
	ExplosionRadius = 5,
	ProjectileVelocity = 40,
	AbilityCooldown = 7.5,
	ModifiersWeightTable = WeightTable.new(modifierWeights),
	ModifierWeights = modifierWeights,
	ModifiersGiven = { Enum2.Modifier.StunImmune },
	EnemyIgnoreList = {
		"Titus",
		"Conserver",
		"Hex Weaver",
		"Reaver",
		"Hex's Maw",
		"Conjurer",
		"Reaper"
	}
}