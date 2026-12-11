local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Speed = 5,
	HealthPerDifficulty = { Act2Easy = 150, Act2 = 300, Act3Easy = 150, Act3 = 300 },
	MaxHealth = 300,
	Reward = 300,
	Defense = 50,
	Attributes = { Enum2.Modifier.FreezeImmune, Enum2.Modifier.StunImmune, Enum2.Modifier.Flying }
}