local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Circuit",
	HealthScale = 0,
	Speed = 5,
	MaxHealth = 2500,
	RewardThreshold = 0.25,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	HealthPerDifficulty = { Trial = 1000 },
	Reward = { PollutedWasteland = 3500, Trial = 1000 },
	Archived = true
}