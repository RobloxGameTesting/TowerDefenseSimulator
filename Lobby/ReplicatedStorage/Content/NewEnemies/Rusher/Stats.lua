local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Shield = 2000,
	Speed = 12,
	MaxHealth = 2000,
	HealthScale = 50,
	Defense = 80,
	Reward = 5000,
	RewardThreshold = 0.5,
	Attributes = {},
	Archived = true,
	Removed = true
}