local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Scale = 1.4,
	Speed = 1.25,
	MaxHealth = 2000000,
	Reward = 1000000,
	RewardThreshold = 0.01,
	Defense = 0,
	Attributes = { Enum2.Modifier.Boss },
	Archived = true
}