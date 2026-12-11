local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3.25,
	Scale = 1.2,
	HealthPerDifficulty = { Hard = 3500, Easy = 1750 },
	Health = 3500,
	Reward = { Hard = 2000, Easy = 2000 },
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	Description = "When Dancers take the stage, their fractured masks conceal the agonized expressions of those trapped behind them. Known for their flexibility, they practice endlessly until dance becomes the only movement their bodies can remember."
}