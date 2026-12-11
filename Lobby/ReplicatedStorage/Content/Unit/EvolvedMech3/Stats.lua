local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules

local Enum2 = require(Modules.Enum)
return {
	Default = {
		Defaults = {
			DisplayName = "Assault Mark III",
			Icon = 94233351519131,
			Health = 2000,
			Damage = 15,
			Speed = 4,
			Cooldown = 0.12,
			Range = 30,
			ExplosionDamage = 50,
			ExplosionRadius = 2,
			Detections = {},
			Attributes = {
				TargetingSlowdownDuration = 2,
				TargetingSpeedMultiplier = 0.5,
				ExplosionDamageFalloff = false,
				MissileSpeed = 50,
				MissileSpread = NumberRange.new(0, 2),
				MissileCooldown = 3,
				MissileBurstCount = 2,
				MissileBurstCooldown = 0.5
			}
		},
		Upgrades = {
			{
				{
					DisplayName = "Mark III",
					Health = 7000,
					Damage = 14,
					Speed = 4,
					Cooldown = 0.17,
					Range = 25,
					ExplosionDamage = 60,
					ExplosionRadius = 2,
					Detections = { [Enum2.StatusEffect.HiddenDetection] = false },
					Attributes = {
						MissileCooldown = 3,
						MissileBurstCount = 2,
						MissileBurstCooldown = 0.5
					}
				},
				{
					DisplayName = "Dawnmaker Mark III",
					Health = 2500,
					Damage = 15,
					Speed = 3,
					Cooldown = 0.15,
					Range = 35,
					ExplosionDamage = 160,
					ExplosionRadius = 2,
					Attributes = {
						TargetingSpeedMultiplier = 0.55,
						MissileCooldown = 2,
						MissileBurstCount = 4,
						MissileBurstCooldown = 0.2
					}
				}
			},
			{
				{
					DisplayName = "Rhino Mark III",
					Health = 8000,
					Damage = 15,
					Speed = 4,
					Cooldown = 0.15,
					Range = 25,
					ExplosionDamage = 60,
					ExplosionRadius = 2,
					Detections = { [Enum2.StatusEffect.HiddenDetection] = false },
					Attributes = {
						MissileCooldown = 3,
						MissileBurstCount = 2,
						MissileBurstCooldown = 0.5
					}
				},
				{
					DisplayName = "Mark III",
					Health = 600,
					Damage = 15,
					Speed = 4,
					Cooldown = 0.12,
					Range = 20,
					ExplosionDamage = 20,
					ExplosionRadius = 2,
					Attributes = {
						MissileCooldown = 2,
						MissileBurstCount = 2,
						MissileBurstCooldown = 0.2
					}
				}
			}
		}
	}
}