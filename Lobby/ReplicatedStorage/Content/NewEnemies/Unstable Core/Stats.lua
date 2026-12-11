local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Scale = 0.9,
	MaxHealth = 300,
	HealthPerDifficulty = {
		Act1 = 300,
		Act1Easy = 150,
		Act2 = 750,
		Act2Easy = 375,
		Act3 = 2500,
		Act3Easy = 1250,
		Act4 = 850,
		Act4Easy = 425
	},
	Speed = 3,
	Attributes = { Enum2.Modifier.FreezeImmune },
	ExplosionRadius = 12,
	UnitDamage = 40,
	CooldownDebuff = 30,
	DebuffDuration = 5,
	DeathAnimationTime = 2,
	RewardThreshold = 0.5,
	Reward = {
		Act1 = 525,
		Act1Easy = 275,
		Act2 = 500,
		Act2Easy = 250,
		Act3 = 4000,
		Act3Easy = 2000,
		Act4 = 850,
		Act4Easy = 425
	},
	Description = "The Unstable Core was created by condensing the sunlight surrounding a solar eclipse into a single power source. The bronze cage that contains it grants the Core what little stability it has. When the cage finally breaks, all of that light escapes at once, and anything caught near it is stunned."
}