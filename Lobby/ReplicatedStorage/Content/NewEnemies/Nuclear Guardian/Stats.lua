local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2.4,
	MaxHealth = 175000,
	Defense = 20,
	Reward = 250000,
	RewardThreshold = 0.5,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	Archived = true
}