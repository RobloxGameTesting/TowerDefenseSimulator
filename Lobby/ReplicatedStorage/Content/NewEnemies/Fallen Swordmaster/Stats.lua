local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	AwardBadgeOnDeath = {
		id = 414534201965758,
		modes = { mode = "Hardcore", difficulty = "Hard" }
	},
	DisplayName = "Void Swordmaster",
	HealthScale = 1,
	Speed = 1.9,
	MaxHealth = 500000,
	HealthPerDifficulty = { Hardcore_Hard = 600000, Hardcore_Easy = 250000 },
	Attributes = { Enum2.Modifier.Boss, Enum2.Modifier.StunImmune },
	Reward = { Hardcore_Hard = 750000, Hardcore_Easy = 375000 },
	RewardThreshold = 0.5
}