local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthPerDifficulty = { Normal = 15, Insane = 20, Easy = 8 },
	Speed = 6,
	MaxHealth = 20,
	Attributes = {}
}