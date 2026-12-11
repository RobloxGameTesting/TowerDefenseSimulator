local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Health = 5000,
	Shield = 25000,
	HealthPerDifficulty = { Act3 = 5000, Act3Easy = 5000 },
	ShieldPerDifficulty = { Act3 = 20000, Act3Easy = 5000 },
	Reward = { Act3 = 8000, Act3Easy = 8000 },
	Speed = 3.65,
	Defense = 50,
	Cooldown = 8,
	Range = 15,
	UnitDamage = 1000,
	RangeDebuffTime = 4,
	RangeDebuff = -25,
	Attributes = { Enum2.Modifier.StunImmune }
}