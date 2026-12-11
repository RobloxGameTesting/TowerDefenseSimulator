local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3.5,
	HealthPerDifficulty = { Easy = 600, Intermediate = 700, Insane = 900 },
	MaxHealth = 600,
	Reward = 600,
	Defense = 35,
	Attributes = {}
}