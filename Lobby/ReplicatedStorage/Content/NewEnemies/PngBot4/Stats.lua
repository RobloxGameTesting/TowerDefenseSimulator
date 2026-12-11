local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthPerDifficulty = { Easy = 700, Insane = 800, Intermediate = 1000 },
	Price = 100,
	Speed = 3,
	MaxHealth = 700,
	Defense = 35,
	Reward = 350,
	Attributes = {}
}