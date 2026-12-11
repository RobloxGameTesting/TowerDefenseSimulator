local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4.5,
	MaxHealth = 120,
	HealthPerDifficulty = { Easy = 120, Intermediate = 120, Insane = 200 },
	Reward = 50,
	Attributes = {}
}