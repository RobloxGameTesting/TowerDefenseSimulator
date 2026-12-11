local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Scale = 1.1,
	Description = "The Echo of Resentment used to be a spellcaster who was called upon by the Queen to teach her son. In a world that hunted casters for being gifted with magic, his task was to help the prince master his own and hide it well enough to survive. His teaching was never kind. Kindness made mistakes seem small, and a single one could cost the Young Master his life. He forbade the prince from practicing outside the castle. Doing so, he warned, would bring down the royal bloodline and bury the kingdom in ash. The prince practiced beyond the castle walls anyway. When the kingdom burned, the Echo died with it, and he rose again among its dead to serve in the army of his student. He spent hundreds of years fully aware of what he had become. Death took most of who he was. The resentment within him survived, and in the centuries since, it has only grown.",
	DisplayName = "Echo of Resentment",
	MaxHealth = 150000,
	Phase2Threshold = 0.5,
	HealthPerDifficulty = { Act2 = 175000, Act2Easy = 75000 },
	RewardThreshold = 0.00625,
	Reward = { Act2 = 575000, Act2Easy = 225000 },
	Speed = 2.4,
	DeathDuration = 4,
	RageMode = { Duration = 3 },
	Attributes = { Enum2.Modifier.Boss },
	Moveset = {
		CurseOfNight = {
			RequiresTarget = true,
			Phase = 1,
			Weight = 1,
			InitialCooldown = 6,
			Cooldown = 8,
			AttackCooldown = 0.5,
			Range = 60,
			Radius = 3,
			MaxStacksPerTarget = 5,
			DebuffValue = 20,
			CastDuration = 2,
			MaxCasts = 3
		},
		Moonfall = {
			RequiresTarget = false,
			FlyingEnabled = true,
			Phase = 1,
			Weight = 1,
			InitialCooldown = 5,
			Cooldown = 27.5,
			AttackCooldown = 12.5,
			Range = 60,
			ProjectileCount = 40,
			StunTime = 4.5,
			UnitDamage = 200,
			ProjectileStagger = NumberRange.new(0.05, 0.15),
			ProjectileSpeed = 60,
			ExplosionRadius = 5
		},
		EyeOfTheEclipse = {
			RequiresTarget = true,
			FlyingEnabled = true,
			Phase = 2,
			Weight = 1,
			InitialCooldown = 0.5,
			Cooldown = 35,
			AttackCooldown = 10,
			StunTime = 7.5,
			UnitDamage = 1000,
			Range = 40,
			AimSpread = NumberRange.new(-5, 5),
			Radius = 8,
			LaserDuration = 3,
			EndLag = 1,
			CastTime = 2
		}
	}
}