local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4.6,
	MaxHealth = 6000,
	Reward = 6000,
	Defense = 15,
	RewardThreshold = 0.5,
	Attributes = { Enum2.Modifier.StunImmune }
}