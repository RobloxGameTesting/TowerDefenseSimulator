local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local WeightTable = require(ReplicatedStorage.Shared.Modules.WeightTable)

local modifierWeights = {
	{ Chance = 50, Modifier = Enum2.Modifier.Bloated },
	{ Chance = 50, Modifier = Enum2.Modifier.Blessed }
}

return {
	Health = 5000,
	HealthPerDifficulty = { Fallen = 10000, SummerExperimental = 2500 },
	Speed = 3,
	Range = 24,
	Reward = { Fallen = 100, SummerExperimental = 2500 },
	ExplosionRadius = 5,
	ProjectileVelocity = 40,
	AbilityCooldown = 7.5,
	ModifiersWeightTable = WeightTable.new(modifierWeights),
	ModifierWeights = modifierWeights,
	ModifiersGiven = { Enum2.Modifier.StunImmune },
	EnemyIgnoreList = {
		"Fallen King",
		"Awakened Fallen King",
		"Templar",
		"Fallen Seraph",
		"Fallen Angel"
	},
	Description = "Fallen Jesters entertained the royal court, their performances bringing joy even as hope vanished along with the magic. They put on spectacular shows and gave gifts unlike anything anyone had seen, yet they could never change the despair seen in the faces of their audience. The day the Queen died, as did their laughter. The curse turned their gifts into tainted presents that strengthen their army. Their performances continue, but no one is there to watch."
}