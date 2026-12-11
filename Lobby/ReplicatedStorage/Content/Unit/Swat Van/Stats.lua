local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Defaults = {
			Range = 5,
			Health = 750,
			Defense = 10,
			Speed = 4.5,
			Cooldown = 0,
			Damage = 0,
			ExplosionDamage = 350,
			ExplosionRadius = 6,
			Detections = { [Enum2.StatusEffect.HiddenDetection] = false },
			Attributes = {}
		},
		Upgrades = {
			{ Speed = 4.5, Health = 1200, Defense = 15, ExplosionDamage = 450 }
		}
	}
}