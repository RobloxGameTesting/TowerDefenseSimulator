local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2.5,
	MaxHealth = 1800,
	Shield = 0,
	HealthPerDifficulty = {
		Act3 = 5000,
		Act3Easy = 2500,
		PollutedWasteland = 6000,
		Chapter1Mission6 = 2500,
		Chapter1Mission7 = 475
	},
	ShieldPerDifficulty = { Act3 = 10000, Act3Easy = 5000 },
	Reward = {
		Badlands = 4000,
		Act3 = 4000,
		Act3Easy = 4000,
		Chapter1Mission6 = 6000,
		Chapter1Mission7 = 600
	},
	RewardThreshold = 0.5,
	Attributes = { Enum2.Modifier.StunImmune }
}