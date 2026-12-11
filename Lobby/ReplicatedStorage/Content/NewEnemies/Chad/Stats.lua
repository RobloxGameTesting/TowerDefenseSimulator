local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	HealthPerDifficulty = { Easy = 80, Intermediate = 100, Insane = 120 },
	MaxHealth = 80,
	Reward = 30,
	Defense = 40,
	Attributes = {}
}