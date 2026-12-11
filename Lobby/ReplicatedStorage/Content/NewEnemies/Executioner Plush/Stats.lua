local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 1.75,
	HealthPerDifficulty = { NilZone = 35000 },
	MaxHealth = 20000,
	Shield = 55000,
	Reward = 100000,
	RewardThreshold = 0.01,
	Defense = 25,
	Attributes = {}
}