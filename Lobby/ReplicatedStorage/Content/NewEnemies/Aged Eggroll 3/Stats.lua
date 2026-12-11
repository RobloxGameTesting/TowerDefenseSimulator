local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Aged Eggroll",
	Speed = 3.75,
	Health = 110,
	HealthPerDifficulty = { Hard = 110, Easy = 55 },
	Reward = { Hard = 150, Easy = 150 },
	Summon = {
		Spawns = {
			{ Name = "Fat Ducky", Chance = 100 }
		},
		Modifiers = {
			{ Modifier = nil, Chance = 100 }
		}
	},
	Attributes = { Enum2.Modifier.HealthRegen }
}