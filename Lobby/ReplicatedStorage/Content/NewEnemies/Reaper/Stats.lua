local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2.5,
	HealthPerDifficulty = { Act3 = 20000, Act3Easy = 12000 },
	MaxHealth = 35000,
	Reward = 40000,
	Defense = 0,
	RewardThreshold = 0.1,
	Summon = {
		Count = 3,
		Spawns = {
			{ Name = "Demon", Chance = 100 }
		}
	},
	Attributes = { Enum2.Modifier.FireImmune, Enum2.Modifier.StunImmune }
}