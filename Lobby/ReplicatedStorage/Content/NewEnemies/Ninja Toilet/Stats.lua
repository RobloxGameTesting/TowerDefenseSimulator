local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4.5,
	HealthPerDifficulty = { Easy = 100, Intermediate = 120, Insane = 150 },
	MaxHealth = 100,
	Reward = 30,
	Hidden = true,
	Attributes = { Enum2.Modifier.Hidden }
}