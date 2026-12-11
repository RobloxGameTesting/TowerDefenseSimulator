local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthPerDifficulty = { Normal = 80, Insane = 100, Easy = 50 },
	Speed = 4,
	MaxHealth = 100,
	Defense = 20,
	Attributes = {}
}