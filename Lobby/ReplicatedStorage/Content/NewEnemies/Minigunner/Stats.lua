local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2.25,
	MaxHealth = 30000,
	Reward = 40000,
	RewardThreshold = 0.1,
	Defense = 30,
	Attributes = { Enum2.Modifier.StunImmune },
	Archived = true
}