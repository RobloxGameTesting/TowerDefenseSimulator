local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 1.2,
	MaxHealth = 7500,
	HealthPerDifficulty = { PlsDonate = 50000, PlsDonateHard = 225000 },
	Reward = { PlsDonate = 100000, PlsDonateHard = 500000 },
	RewardThreshold = 0.01,
	AttackStats = {
		Eureka = {
			SpawnRange = 50,
			Height = 50,
			dtMultiplier = 4,
			Gravity = -5,
			Velocity = 1,
			Amount = 20,
			StunTime = 1.5,
			StunRadius = 12,
			UnitDamage = 100,
			Rate = 25,
			Range = 15
		},
		HammerSlam = { Rate = 40, UnitDamage = 100, StunRadius = 100, StunTime = 3 },
		CatSummon = {
			Rate = 40,
			Spawns = {
				Cat = {
					Amount = 10,
					Delay = 0.3,
					Modifiers = { [Enum2.Modifier.Bloated] = true }
				}
			}
		}
	},
	GlobalCooldown = 17,
	Attributes = { Enum2.Modifier.Boss, Enum2.Modifier.StunImmune }
}