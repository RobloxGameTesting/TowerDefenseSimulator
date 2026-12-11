local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Speed = 6,
	HealthPerDifficulty = { Act2Easy = 750, Act2 = 1500, Act3Easy = 1000, Act3 = 1750 },
	MaxHealth = 1500,
	Reward = 2000,
	RewardThreshold = 0.5,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	SpitCooldown = 10,
	ExplosionRadius = 4,
	SpitRange = 18,
	BurstDelay = 0.67,
	ProjectileCount = 3,
	ProjectileVelocity = 25,
	FatigueDebuff = 20,
	FatigueDuration = 5,
	BuffLifetime = 0.1,
	BuffAmount = 15,
	PuddleData = { LifeTime = 1, Cooldown = 1, Radius = 2 }
}