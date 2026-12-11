local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthPerDifficulty = { Normal = 30, Insane = 50, Easy = 15 },
	Speed = 5,
	MaxHealth = 50,
	Attributes = {}
}