local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Health = 2500,
	HealthPerDifficulty = { Easy = 5000, Hard = 40000, Frost = 6250 },
	Speed = 0.001,
	Scale = 1.5,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.Flying }
}