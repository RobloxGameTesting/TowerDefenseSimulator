local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules

local Enum2 = require(Modules.Enum)
return {
	Default = {
		Defaults = {
			DisplayName = "C.M.D.R. Mark V",
			Icon = 113367158519553,
			Health = 7000,
			Damage = 15,
			Speed = 4,
			Cooldown = 0.1,
			Range = 35,
			ExplosionDamage = 125,
			ExplosionRadius = 2.5,
			Detections = {
				[Enum2.StatusEffect.HiddenDetection] = true,
				[Enum2.StatusEffect.LeadDetection] = true
			},
			Attributes = {
				LandingDuration = 3,
				LandingImpactDelay = 0.4,
				LandingRadius = 20,
				LandingDamage = 1000,
				LandingKnockbackForce = 40,
				TargetingSlowdownDuration = 3,
				TargetingSpeedMultiplier = 0.5,
				ExplosionDamageFalloff = false,
				MissileSpeed = 50,
				MissileSpread = NumberRange.new(0, 2),
				MissileCooldown = 5,
				MissileBurstCount = 4,
				MissileBurstCooldown = 0.2,
				GrenadeSpeed = 50,
				GrenadeWindupDuration = 0.5,
				GrenadeFollowThroughDuration = 1.5,
				HealGrenadeCooldown = 8,
				HealGrenadeAmount = 3000,
				HealGrenadeRadius = 6,
				WeaknessGrenadeCooldown = 20,
				WeaknessGrenadeRadius = 4,
				WeaknessGrenadeDuration = 5,
				WeaknessDamageBonus = 0.15,
				ShieldBashRange = 8.5,
				ShieldBashAngle = 60,
				ShieldBashDamage = 1111,
				ShieldBashCooldown = 1.25,
				ShieldBashWindupDuration = 0.5,
				ShieldBashHitboxDuration = 0.25,
				ShieldBashFollowThroughDuration = 1,
				ShieldBashKnockbackForce = 35,
				DeathExplosionRadius = 20,
				DeathExplosionDamage = 1250,
				DeathExplosionDelay = 2
			}
		},
		Upgrades = {}
	}
}