local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	MaxHealth = 250,
	HealthPerDifficulty = { Trial = 400, Intermediate = 320, Molten = 320 },
	Reward = { Molten = 450, SummerHard = 200, Trial = 150, Intermediate = 450 },
	Defense = 60,
	Attributes = { Enum2.Modifier.FreezeImmune, Enum2.Modifier.FireImmune, Enum2.Modifier.StunImmune }
}