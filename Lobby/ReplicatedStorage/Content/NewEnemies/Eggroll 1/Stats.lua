local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Eggroll",
	Speed = 3.25,
	Health = 35,
	HealthPerDifficulty = { Hard = 20, Easy = 10 },
	Reward = { Hard = 80, Easy = 80 },
	Summon = {
		Spawns = {
			{ Name = "Ducky", Chance = 100 }
		},
		Modifiers = {
			{ Modifier = Enum2.Modifier.Nimble, Chance = 100 }
		}
	},
	Attributes = { Enum2.Modifier.HealthRegen }
}