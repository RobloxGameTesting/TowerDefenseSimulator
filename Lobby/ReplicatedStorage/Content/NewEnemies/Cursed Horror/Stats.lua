local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	HealthPerDifficulty = { Act3Easy = 300, Act3 = 700, Badlands = 250 },
	MaxHealth = 1000,
	Reward = 450,
	Defense = 50,
	UnitDamage = 100,
	StunTime = 0,
	StunRadius = 0,
	Attributes = { Enum2.Modifier.FreezeImmune, Enum2.Modifier.Flying }
}