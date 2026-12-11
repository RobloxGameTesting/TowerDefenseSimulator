local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Aged Eggroll",
	Speed = 3.25,
	Health = 130,
	HealthPerDifficulty = { Hard = 130, Easy = 65 },
	Reward = { Hard = 150, Easy = 150 },
	Summon = {
		Spawns = {
			{ Name = "Fat Ducky", Chance = 100 }
		},
		Modifiers = {
			{ Modifier = Enum2.Modifier.Bloated, Chance = 100 }
		}
	},
	Attributes = { Enum2.Modifier.HealthRegen }
}