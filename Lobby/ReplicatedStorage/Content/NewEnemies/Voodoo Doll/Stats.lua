local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	MaxHealth = 4000,
	Shield = 2500,
	Reward = 8000,
	RewardThreshold = 0.25,
	Attributes = { Enum2.Modifier.Flying }
}