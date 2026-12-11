local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Aged Eggroll",
	Speed = 2.75,
	Health = 125,
	HealthPerDifficulty = { Hard = 150, Easy = 75 },
	Reward = { Hard = 150, Easy = 150 },
	Summon = {
		Spawns = {
			{ Name = "Fat Ducky", Chance = 100 }
		},
		Modifiers = {
			{ Modifier = Enum2.Modifier.Nimble, Chance = 100 }
		}
	},
	Attributes = { Enum2.Modifier.HealthRegen }
}