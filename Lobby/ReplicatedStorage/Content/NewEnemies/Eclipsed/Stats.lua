local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Speed = 3.5,
	HealthPerDifficulty = { Act3 = 8000, Act3Easy = 4000, NilZone = 2500 },
	MaxHealth = 3500,
	Defense = 60,
	Reward = { Act3 = 6000, Act3Easy = 6000, NilZone = 5000 },
	RewardThreshold = 0.25,
	Attributes = {
		Enum2.Modifier.StunImmune,
		Enum2.Modifier.FreezeImmune,
		Enum2.Modifier.ExplosionImmune,
		Enum2.Modifier.MoltenCorpse
	}
}