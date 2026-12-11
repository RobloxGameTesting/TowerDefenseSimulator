local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3.7,
	MaxHealth = 1000,
	Shield = 7000,
	HealthPerDifficulty = { Act3 = 1000, Act3Easy = 500 },
	ShieldPerDifficulty = { Act3 = 7000, Act3Easy = 3500 },
	Reward = { Act3 = 2000, Act3Easy = 2000 },
	Defense = 30,
	Attributes = { Enum2.Modifier.StunImmune }
}