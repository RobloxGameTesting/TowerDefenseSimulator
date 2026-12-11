local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 1,
	MaxHealth = 2500,
	Reward = 5000,
	RewardThreshold = 0.1,
	Attributes = {},
	Archived = true
}