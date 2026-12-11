return {
	Default = {
		Defaults = {
			DisplayName = "Mark II",
			Icon = 77426732596418,
			Health = 3500,
			Damage = 9,
			Speed = 4,
			Cooldown = 0.19,
			Range = 22,
			ExplosionDamage = 0,
			ExplosionRadius = 0,
			Detections = {},
			Attributes = {
				TargetingSlowdownDuration = 2,
				TargetingSpeedMultiplier = 0.65,
				ExplosionDamageFalloff = false,
				MissileSpeed = 50,
				MissileSpread = NumberRange.new(0, 4),
				MissileCooldown = 0,
				MissileBurstCount = 0,
				MissileBurstCooldown = 0
			}
		},
		Upgrades = {
			{
				DisplayName = "F.M.B. Mark II",
				Health = 5000,
				Damage = 9,
				Speed = 4,
				Cooldown = 0.19,
				Range = 22,
				ExplosionDamage = 20,
				ExplosionRadius = 2,
				Attributes = {
					MissileCooldown = 3,
					MissileBurstCount = 2,
					MissileBurstCooldown = 0.5
				}
			}
		}
	}
}