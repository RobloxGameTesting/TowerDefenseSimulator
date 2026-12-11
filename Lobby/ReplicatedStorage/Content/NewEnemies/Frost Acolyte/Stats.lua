local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Blizzard Wizard",
	HealthPerDifficulty = { Frost = 3000 },
	MaxHealth = 3000,
	Speed = 3.3,
	Scale = 1.25,
	Threshold = 0.5,
	Reward = { Frost = 2250 },
	rewardThreshold = 0.33,
	Attacks = {
		Summon = {
			Amount = 2,
			Delay = 1,
			Cooldown = 15,
			Spawns = {
				{ Name = "Snow Minion", Weight = 100 }
			},
			Modifiers = {
				{ Modifier = nil, Chance = 100 }
			}
		}
	},
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune }
}