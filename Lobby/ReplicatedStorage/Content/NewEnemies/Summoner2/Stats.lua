local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Necromancer King",
	Scale = 1.25,
	Speed = 4,
	MaxHealth = 125000,
	HealthPerDifficulty = { Trial = 25000 },
	Reward = { Trial = 25000, PollutedWasteland = 200000 },
	RewardThreshold = 0.2,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	Archived = true
}