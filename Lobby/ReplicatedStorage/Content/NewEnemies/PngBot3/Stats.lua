local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthPerDifficulty = { Easy = 260, Insane = 500, Intermediate = 400 },
	Speed = 4,
	MaxHealth = 260,
	Reward = 150,
	Defense = 20,
	Attributes = {}
}