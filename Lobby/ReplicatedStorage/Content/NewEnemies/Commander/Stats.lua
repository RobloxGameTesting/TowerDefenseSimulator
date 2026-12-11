local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 250,
	Speed = 3.5,
	MaxHealth = 8000,
	Reward = 12000,
	RewardThreshold = 0.25,
	Defense = 0,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	Archived = true
}