local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthPerDifficulty = { PVP_highRanks = 20000, SummerExperimental = 20000 },
	Reward = { Fallen = 45000, PVP_highRanks = 20000, SummerExperimental = 10000 },
	Health = 45000,
	Speed = 2,
	Damage = 150,
	StunTime = 3,
	AttackCD = 10,
	SwingFOV = 160,
	HitRadius = 8,
	RewardThreshold = 0.25,
	Defense = 30,
	Scale = 1.2,
	Attributes = { Enum2.Modifier.StunImmune },
	Description = "Fallen Guardians stood watch at the front of the castle, the first line of defense against any who would threaten their kingdom. All who entered honored them, and on the battlefield they were the most feared warriors."
}