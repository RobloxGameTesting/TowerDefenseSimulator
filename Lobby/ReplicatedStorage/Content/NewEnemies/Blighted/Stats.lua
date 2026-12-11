local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3,
	Defense = 0,
	Health = 4000,
	HealthPerDifficulty = { Hard = 5000, Easy = 4500, NilZone2 = 500 },
	Reward = { Hard = 1200, Easy = 2000 },
	Attributes = { Enum2.Modifier.StunImmune },
	Scale = 1.1
}