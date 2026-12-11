local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Speed = 3.5,
	HealthPerDifficulty = { Act2Easy = 100, Act2 = 250, Act3Easy = 200, Act3 = 400 },
	MaxHealth = 100,
	PanicPerc = 30,
	PanicAggroModifierPerc = 50,
	PanicSpawnRateMult = 2,
	Shield = 50,
	Reward = 100,
	Attributes = { Enum2.Modifier.StunImmune },
	Summon = {
		Spawns = {
			{ Name = "Hex Minion", Chance = 50, Delay = 2 },
			{ Name = "Hex Wraith", Chance = 25, Delay = 2 }
		},
		Modifiers = {
			{ Modifier = nil, Chance = 20 },
			{ Modifier = Enum2.Modifier.Nimble, Chance = 30 },
			{ Modifier = Enum2.Modifier.Bloated, Chance = 10 },
			{ Modifier = Enum2.Modifier.HealthRegen, Chance = 20 },
			{ Modifier = Enum2.Modifier.Aggro, Chance = 10 },
			{ Modifier = Enum2.Modifier.Hidden, Chance = 20 }
		}
	}
}