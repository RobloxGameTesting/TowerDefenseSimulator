local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Health = 12500,
	HealthPerDifficulty = { Easy = 1500, Hard = 4500, Frost = 7500 },
	Defense = 25,
	Reward = { Easy = 2500, Hard = 5000, Frost = 4500 },
	RewardThreshold = 0.25,
	Speed = 2.2,
	Scale = 1.3,
	Range = 28,
	ExplosionRadius = 10,
	UnitDamage = 150,
	StunTime = 3,
	Cooldown = 20,
	Attributes = { Enum2.Modifier.Flying },
	Description = "Frost Mages are envied by the Crying Angels for reaching sainthood in their beliefs where the Frost Spirit grants them a portion of its power. Though chained by their duties, they remain devoted followers, their clothing reflecting both their strict order and granted freedoms. They fire ice projectiles at towers and units, dealing Area of Effect damage."
}