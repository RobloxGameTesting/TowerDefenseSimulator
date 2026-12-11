local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4.35,
	HealthPerDifficulty = { Easy = 120, Intermediate = 140, Insane = 200 },
	MaxHealth = 100,
	Reward = 60,
	Attributes = {}
}