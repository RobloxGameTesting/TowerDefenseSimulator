local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Health = 12500,
	HealthPerDifficulty = { Fallen = 15000, PVP_highRanks = 8000, SummerExperimental = 8000 },
	Shield = 5000,
	Speed = 1.5,
	DashSpeed = 6,
	Reward = { Insane = 12000, Fallen = 15000, PVP_highRanks = 12000, SummerExperimental = 6000 },
	RewardThreshold = 0.25,
	Defense = 50,
	DashTime = 4,
	Attributes = { Enum2.Modifier.StunImmune },
	Description = "Fallen Shields were trained to absorb incoming attacks while protecting their allies. They stood before the throne as the final defense to invaders. The curse tarnished them as all fell under control of the Fallen King. They protect nothing now but the one who once had everything."
}