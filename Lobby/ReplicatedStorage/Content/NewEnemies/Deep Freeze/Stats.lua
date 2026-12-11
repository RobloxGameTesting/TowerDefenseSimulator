local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Health = 6000,
	Speed = 3.4,
	Defense = 0,
	Scale = 1.6,
	HealthPerDifficulty = { Easy = 800, Hard = 2500, Frost = 7500 },
	Reward = { Easy = 1000, Hard = 2500, Frost = 4500 },
	RewardThreshold = 0.2,
	Attributes = { Enum2.Modifier.Lead, Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	Description = "The Deep Freeze is a formidable addition to the Frost Army. These slow but sturdy creatures clear paths for smaller units. Protected by reinforced armor as they travel the battlefield, Deep Freezes are natural frontline leaders in combat."
}