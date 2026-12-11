local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3.5,
	HealthPerDifficulty = { Easy = 16, Intermediate = 24, Insane = 32 },
	MaxHealth = 16,
	Reward = 15,
	Attributes = {}
}