local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	DisplayName = "Icarus",
	Scale = 1.25,
	Description = "Icarus' core was created by condensing pure sunlight until it solidified. The energy they carry makes them nearly weightless, allowing them to drift silently above the fight. If one is shot down, its core destabilizes and explodes across a wide radius, weakening anything caught in the blast.",
	MaxHealth = 8000,
	HealthPerDifficulty = { Act4 = 8000, Act4Easy = 2500 },
	Speed = 4.25,
	Reward = { Act4 = 15000, Act4Easy = 10000 },
	Attributes = { Enum2.Modifier.Flying, Enum2.Modifier.FreezeImmune, Enum2.Modifier.StunImmune },
	ExplosionRadius = 25,
	UnitDamage = 150,
	CooldownDebuff = 0,
	RangeDebuff = 35,
	DebuffDuration = 3.5,
	DeathAnimationTime = 2
}