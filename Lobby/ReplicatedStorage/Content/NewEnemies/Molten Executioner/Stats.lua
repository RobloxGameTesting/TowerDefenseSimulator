local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2,
	Health = 27500,
	HealthPerDifficulty = { SummerMedium = 20000 },
	Reward = 30000,
	RewardThreshold = 0.025,
	Attributes = { Enum2.Modifier.HealthRegen },
	CheckDelay = 1,
	StunDuration = 8,
	AttackCooldown = 5,
	Range = 6
}