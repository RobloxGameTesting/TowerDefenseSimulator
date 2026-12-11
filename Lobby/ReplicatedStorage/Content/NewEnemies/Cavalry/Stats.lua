local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2.25,
	MaxHealth = 15000,
	Reward = 17500,
	Defense = 25,
	RewardThreshold = 0.25,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	Archived = true
}