local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2,
	MaxHealth = 20000,
	Reward = 25000,
	RewardThreshold = 0.25,
	Attributes = {}
}