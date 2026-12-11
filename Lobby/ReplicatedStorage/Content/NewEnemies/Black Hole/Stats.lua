local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Scale = 1.5,
	MaxHealth = 7500,
	HealthPerDifficulty = { Act3 = 9000, Act3Easy = 4000, Act4 = 10000, Act4Easy = 4750 },
	Speed = 2,
	DeathDuration = 3,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	RewardThreshold = 0.125,
	Reward = { Act3 = 10000, Act3Easy = 6000, Act4 = 6250, Act4Easy = 3125 },
	Range = 30,
	ExplosionRadius = 6,
	StunDuration = 3.5,
	UnitDamage = 450,
	CooldownDebuff = 0,
	DebuffDuration = 0,
	InitialAttackDelay = 6,
	Windup = 0.75,
	Recovery = 1,
	AttackCooldown = 15,
	ProjectileSpeed = 30,
	InitialSummonDelay = 2,
	SummonCooldown = 22.5,
	SummonCastTime = 1.5,
	SummonRecovery = 0.5,
	Summons = {
		{ enemy = "Meteorite", amount = 1 },
		{ enemy = "Comet", amount = 2 }
	},
	Description = "The lantern a Black Hole carries is cast in the same bronze as the Unstable Core’s cage, and it holds a smaller piece of the same eclipse. When the Black Hole hurls that light, it bursts on impact, leaving whatever it hits stunned. Raised high, the same lantern calls Meteorites and Comets to its side. As it walks, it gives off a low hum, swallowing the light around it. It has no face, yet it always seems to be staring right at you."
}