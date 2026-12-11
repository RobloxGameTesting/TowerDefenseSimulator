local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Speed = 4,
	MaxHealth = 60,
	HealthPerDifficulty = { PlsDonate = 500, PlsDonateHard = 1000 },
	Reward = 1000,
	Defense = 30,
	Attributes = { Enum2.Modifier.Flying }
}