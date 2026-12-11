local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Eggroll",
	Speed = 3.25,
	Health = 35,
	HealthPerDifficulty = { Hard = 15, Easy = 7 },
	Reward = { Hard = 30, Easy = 30 },
	Summon = {
		Spawns = {
			{ Name = "Ducky", Chance = 100 }
		},
		Modifiers = {
			{ Modifier = nil, Chance = 100 }
		}
	},
	Attributes = { Enum2.Modifier.HealthRegen }
}