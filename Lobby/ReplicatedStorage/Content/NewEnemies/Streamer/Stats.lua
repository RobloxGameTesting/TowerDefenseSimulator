local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 6,
	HealthPerDifficulty = { Easy = 36, Intermediate = 50, Insane = 60 },
	MaxHealth = 36,
	Reward = 20,
	Attributes = {}
}