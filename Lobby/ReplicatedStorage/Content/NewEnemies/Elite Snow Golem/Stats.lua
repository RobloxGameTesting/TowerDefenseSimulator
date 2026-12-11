local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	DisplayName = "Frostbane",
	Speed = 3.2,
	Scale = 1.45,
	MaxHealth = 650,
	HealthPerDifficulty = { Easy = 150, Hard = 300, Frost = 3200 },
	Reward = { Easy = 200, Hard = 300, Frost = 2400 },
	RewardThreshold = 0.33,
	AmountSpawn = 10,
	Description = "",
	Attributes = { Enum2.Modifier.StunImmune }
}