local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 1,
	Speed = 2.5,
	MaxHealth = 20,
	Defense = 25,
	Attributes = {},
	IsHardcore = true
}