local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3,
	MaxHealth = 8000,
	HealthPerDifficulty = { Trial = 20000 },
	Reward = 8000,
	Defense = 40,
	Attributes = {}
}