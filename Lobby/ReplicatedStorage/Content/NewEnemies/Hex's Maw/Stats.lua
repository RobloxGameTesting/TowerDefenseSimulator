local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	HealthPerDifficulty = { Act2Easy = 15000, Act2 = 27500, Act3Easy = 17500, Act3 = 30000 },
	Health = 20000,
	Damage = 150,
	StunTime = 3.5,
	AttackCD = 10,
	SwingFOV = 160,
	HitRadius = 8,
	Reward = 20000,
	RewardThreshold = 0.1,
	Speed = 2.3,
	Defense = 50,
	Attributes = { Enum2.Modifier.StunImmune }
}