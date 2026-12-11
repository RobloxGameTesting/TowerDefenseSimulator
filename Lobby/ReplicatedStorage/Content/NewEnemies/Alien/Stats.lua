local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Speed = 4.5,
	MaxHealth = 60,
	HealthPerDifficulty = { PlsDonate = 1000, PlsDonateHard = 1750 },
	Reward = 1750,
	RewardThreshold = 0.5,
	Defense = 30,
	Attributes = { Enum2.Modifier.FreezeImmune, Enum2.Modifier.StunImmune }
}