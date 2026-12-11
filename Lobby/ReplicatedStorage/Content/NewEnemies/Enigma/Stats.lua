local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 10,
	HealthPerDifficulty = { Act3Easy = 250, Act3 = 500, NilZone = 2000, NilZone2 = 2000 },
	MaxHealth = 100,
	Defense = 0,
	Reward = 2000,
	Attributes = { Enum2.Modifier.FreezeImmune },
	Summon = {
		Amount = 1,
		Spawns = {
			{ Name = "Actor1", Chance = 50, Delay = 0.1 },
			{ Name = "Actor2", Chance = 25, Delay = 0.1 },
			{ Name = "Actor3", Chance = 25, Delay = 0.1 }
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