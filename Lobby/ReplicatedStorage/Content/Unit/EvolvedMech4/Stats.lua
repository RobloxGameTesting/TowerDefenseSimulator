local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules

local Enum2 = require(Modules.Enum)
return {
	Default = {
		Defaults = {
			DisplayName = "Iron Storm Mark IV",
			Icon = 102410279748979,
			Health = 6000,
			Damage = 45,
			Speed = 3,
			Cooldown = 0.1,
			Range = 30,
			ExplosionDamage = 50,
			ExplosionRadius = 2,
			Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
			Attributes = {
				TargetingSlowdownDuration = 2,
				TargetingSpeedMultiplier = 0.6,
				ExplosionDamageFalloff = false,
				MissileSpeed = 50,
				MissileSpread = NumberRange.new(0, 4),
				MissileCooldown = 3,
				MissileBurstCount = 4,
				MissileBurstCooldown = 0.5
			}
		},
		Upgrades = {}
	}
}