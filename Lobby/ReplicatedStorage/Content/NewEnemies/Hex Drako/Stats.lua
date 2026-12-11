local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	MaxHealth = 1000,
	HealthPerDifficulty = { Act3 = 1000, Act3Easy = 500 },
	Defense = 100,
	Reward = 500,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune }
}