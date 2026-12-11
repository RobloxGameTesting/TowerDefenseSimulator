local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 5.35,
	MaxHealth = 50,
	HealthPerDifficulty = { Easy = 50, Intermediate = 70, Insane = 100 },
	Reward = 15,
	Attributes = {}
}