local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 5,
	MaxHealth = 20,
	HealthPerDifficulty = { PollutedWasteland = 50 },
	Reward = { PollutedWasteland = 50 },
	Attributes = { Enum2.Modifier.Hidden }
}