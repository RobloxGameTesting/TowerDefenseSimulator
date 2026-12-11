local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	MaxHealth = 20000,
	Description = "Among Umbra’s lunar ranks, Artemis is the title given to whoever leads the hunt. It is said that their armor was hammered out of moonlight, and that it still draws in the moon’s energy for its wearer to use. Pale light splits across their face and chest, the price their body pays to wield such power. Those they are sent to find rarely live to see morning.",
	HealthPerDifficulty = { Act3 = 22500, Act3Easy = 10000, Act4 = 6600, Act4Easy = 3300 },
	Speed = 3.3,
	Reward = { Act3 = 25000, Act3Easy = 12500, Act4 = 6250, Act4Easy = 4125 },
	RewardThreshold = 0.125,
	Scale = 1.5,
	HitboxIgnoredParts = { "Bow", "Arrow" },
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	BurstCount = 3,
	UnitDamage = 750,
	StunTime = 5,
	FatigueDebuff = 25,
	RangeDebuff = 15,
	Range = 100,
	InitialCooldown = 5,
	AttackCooldown = 15,
	EquipTime = 0.75,
	UnequipTime = 0.5,
	ArrowDrawTime = 0.8,
	FireAnimationTime = 1,
	ProjectileSpeed = 50,
	DeathDuration = NumberRange.new(0, 0)
}