local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthPerDifficulty = { Normal = 140, Insane = 200, Easy = 80 },
	Price = 100,
	Speed = 3,
	MaxHealth = 200,
	Defense = 35,
	Attributes = {}
}