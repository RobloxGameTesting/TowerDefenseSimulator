local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Speed = 5.5,
	MaxHealth = 50,
	HealthPerDifficulty = { PlsDonate = 65, PlsDonateHard = 100 },
	Defense = 25,
	Reward = 100,
	Attributes = { Enum2.Modifier.FreezeImmune, Enum2.Modifier.StunImmune }
}