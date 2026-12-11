local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	MaxHealth = 45,
	HealthPerDifficulty = { Badlands = 60 },
	Reward = 50,
	Hidden = true,
	Attributes = { Enum2.Modifier.Hidden }
}