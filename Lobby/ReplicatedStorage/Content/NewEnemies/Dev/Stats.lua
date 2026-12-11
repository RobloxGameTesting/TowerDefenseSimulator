local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Speed = 3,
	MaxHealth = 200,
	HealthPerDifficulty = { PlsDonate = 1000, PlsDonateHard = 2500 },
	Defense = 75,
	Reward = 2000,
	RewardThreshold = 0.5,
	Attributes = { Enum2.Modifier.FreezeImmune, Enum2.Modifier.StunImmune }
}