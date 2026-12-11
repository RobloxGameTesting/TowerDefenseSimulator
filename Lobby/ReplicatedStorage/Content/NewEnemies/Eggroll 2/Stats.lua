local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Eggroll",
	Speed = 3.25,
	Health = 35,
	HealthPerDifficulty = { Hard = 17, Easy = 9 },
	Reward = { Hard = 35, Easy = 35 },
	Summon = {
		Spawns = {
			{ Name = "Ducky", Chance = 100 }
		},
		Modifiers = {
			{ Modifier = Enum2.Modifier.Bloated, Chance = 100 }
		}
	},
	Attributes = { Enum2.Modifier.HealthRegen }
}