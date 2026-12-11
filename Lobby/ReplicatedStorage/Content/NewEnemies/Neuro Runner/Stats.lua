local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Speed = 6,
	HealthPerDifficulty = { Act1Easy = 125, Act1 = 250 },
	MaxHealth = 250,
	Reward = 250,
	Defense = 50,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune }
}