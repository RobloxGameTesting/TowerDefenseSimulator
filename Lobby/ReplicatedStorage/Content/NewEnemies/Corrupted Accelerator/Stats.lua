local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Null Accelerator",
	Description = "Accelerator watched the creature raise a version of his own particle accelerator, the device hummed loudly. In a flash of purple light, it fired — and suddenly Accelerator found himself standing where Engineer had been. Accelerator's mind couldn't understand. How did the Nil Zone copy something this complex, then change it?",
	Speed = 3.25,
	Scale = 2,
	Health = 135000,
	HealthPerDifficulty = { Act3 = 135000, Act3Easy = 35000, NilZone2 = 30000 },
	Reward = { Act3 = 50000, Act3Easy = 30000, NilZone2 = 30000 },
	RewardThreshold = 0.25,
	Defense = 60,
	Attributes = { Enum2.Modifier.StunImmune },
	AttackRecharge = 10,
	StunTime = 6,
	Range = 10,
	TowerSwappingRange = 25
}