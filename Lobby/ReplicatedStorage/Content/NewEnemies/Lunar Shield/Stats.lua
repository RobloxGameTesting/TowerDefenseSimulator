local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Scale = 0.9,
	Description = "The Lunar Shields were created by Umbra to be among the last who would stand between her and her enemies. It is speculated that there is nothing inside the armor but moonlight. They never speak, yet anyone who comes near one feels a strange sense of peace.",
	Shield = 26000,
	ShieldPerDifficulty = { Act4 = 26000, Act4Easy = 8000 },
	Speed = 9,
	ShieldBrokenSpeed = 2.6,
	MaxHealth = 16000,
	HealthPerDifficulty = { Act4 = 20000, Act4Easy = 6000 },
	Reward = { Act4 = 20000, Act4Easy = 10000 },
	EnemyModifiers = {
		{ Modifier = Enum2.Modifier.Tank, Chance = 100 }
	},
	Defense = 75,
	DefenseNoShield = 20,
	AmountSpawn = 6,
	SpawnEnemy = "Cobalt Guard",
	SpawnPeriod = 0.5,
	Attributes = { Enum2.Modifier.FreezeImmune, Enum2.Modifier.StunImmune },
	Archived = true
}