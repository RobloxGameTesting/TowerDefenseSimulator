local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Description = "Cherubs are worshippers of the crescent moon. Their fractured wings are a sign that they have turned from the glory of the light and abandoned its path. Its halo has snapped in two, leaving the shape of a crescent.",
	Speed = 5.5,
	MaxHealth = 140,
	HealthPerDifficulty = {
		Act2 = 140,
		Act2Easy = 70,
		Act3 = 80,
		Act3Easy = 40,
		Act4 = 85,
		Act4Easy = 35
	},
	Reward = {
		Act2 = 90,
		Act2Easy = 45,
		Act3 = 120,
		Act3Easy = 80,
		Act4 = 85,
		Act4Easy = 75
	},
	Attributes = { Enum2.Modifier.Flying }
}