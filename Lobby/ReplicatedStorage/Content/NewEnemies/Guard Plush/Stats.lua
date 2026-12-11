local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3,
	MaxHealth = 2500,
	Shield = 1500,
	Reward = 6000,
	RewardThreshold = 0.25,
	Attributes = { Enum2.Modifier.Lead, Enum2.Modifier.StunImmune }
}