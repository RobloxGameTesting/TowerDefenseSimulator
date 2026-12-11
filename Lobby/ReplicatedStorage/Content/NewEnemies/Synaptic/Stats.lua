local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Speed = 6.5,
	HealthPerDifficulty = { Act1Easy = 750, Act1 = 1200 },
	MaxHealth = 1200,
	Reward = 1750,
	RewardThreshold = 0.5,
	Defense = 50,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	BuffLifetime = 0.1,
	BuffAmount = 10,
	PuddleData = { LifeTime = 1, Cooldown = 1, Radius = 2 }
}