local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Shivergeist",
	Health = 3750,
	HealthPerDifficulty = { Frost = 3750 },
	Reward = { Frost = 2250 },
	RewardThreshold = 0.5,
	Speed = 5.25,
	Defense = 0,
	Scale = 1.35,
	Attributes = { Enum2.Modifier.Hidden, Enum2.Modifier.Ghost, Enum2.Modifier.StunImmune },
	BuffAmount = 33,
	BuffRadius = 15,
	BuffDuration = 5,
	BuffDisplayDuration = 0,
	Description = ""
}