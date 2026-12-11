local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthPerDifficulty = {
		Act2Easy = 4000,
		Act2 = 7000,
		Act3Easy = 5000,
		Act3 = 10000,
		Badlands = 15000
	},
	Health = 8000,
	Speed = 1.5,
	Reward = 20000,
	RewardThreshold = 0.25,
	HiddenModePerc = 0.5,
	Defense = 50,
	Attributes = { Enum2.Modifier.FreezeImmune, Enum2.Modifier.StunImmune },
	Attacks = {
		Summon = {
			Amount = 6,
			Delay = 0.5,
			Cooldown = 35,
			Spawns = {
				{ Name = "Giant Skeleton", Weight = 60 },
				{ Name = "Necromancer", Weight = 40 }
			}
		}
	}
}