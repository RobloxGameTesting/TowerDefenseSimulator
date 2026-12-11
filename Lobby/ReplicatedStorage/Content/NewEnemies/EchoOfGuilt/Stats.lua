local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Scale = 1.25,
	DisplayName = "Echo of Guilt",
	Description = "The Echo of Guilt carries the weight of everyone’s guilt and can peer into the thoughts of any who stand before it. It speaks only as “we”, using the memories it sees to wound, and it says aloud the things a person could never bring themselves to say. The tower has given it two voices. One weeps with pity for whoever faces it, and the other condemns them.",
	MaxHealth = 350000,
	HealthPerDifficulty = { Act3 = 400000, Act3Easy = 162500 },
	RewardThreshold = 0.01,
	Reward = { Act3 = 550000, Act3Easy = 300000 },
	Speed = 1.2,
	Phase2Threshold = 0.65,
	DeathDuration = 6.6,
	AttackCooldown = 2,
	Attributes = { Enum2.Modifier.Boss, Enum2.Modifier.FreezeImmune, Enum2.Modifier.StunImmune },
	Moveset = {
		HarshSun = {
			Phase = 2,
			Weight = 1,
			InitialCooldown = 6,
			Cooldown = 30,
			Range = 60,
			Radius = 7.5,
			WindupTime = 1,
			Duration = 4,
			ZoneDuration = 32,
			RangeReductionPercent = 15,
			CooldownIncreasePercent = 75
		},
		SolarFlare = {
			Phase = 1,
			Weight = 1,
			InitialCooldown = 15,
			Cooldown = 60,
			Range = 60,
			Width = 5,
			TargetCount = 12,
			StunDuration = 4,
			UnitDamage = 350,
			WindupTime = 2,
			DamageDelay = 2.4,
			Duration = 4.9
		},
		HeatWave = {
			Phase = 2,
			Weight = 1,
			InitialCooldown = 12,
			Cooldown = 60,
			Width = 10,
			ProjectileSpeed = 20,
			StunDuration = 4,
			UnitDamage = 150,
			WindupTime = 2.6,
			Duration = 6
		},
		HeavenlyReinforcements = {
			Phase = 1,
			Weight = 1,
			InitialCooldown = 18,
			Cooldown = 60,
			WindupTime = 3,
			Duration = 4,
			SpawnDistance = 8,
			SpawnRadius = 5,
			SpawnSpacing = 2.5,
			SpawnSpread = 1.1,
			Spawns = {
				{ Name = "Unstable Core", Count = 2 },
				{ Name = "Trailblazer", Count = 2 }
			}
		}
	}
}