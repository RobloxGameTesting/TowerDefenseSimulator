local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3,
	MaxHealth = 3500,
	Reward = 4500,
	RewardThreshold = 0.5,
	Defense = 40,
	Attributes = { Enum2.Modifier.StunImmune },
	Archived = true
}