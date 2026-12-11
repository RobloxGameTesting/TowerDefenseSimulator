local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 35,
		Health = 1250,
		Speed = 3,
		ExplosionRadius = 4,
		MissileTime = 2,
		Cooldown = 0.2,
		ExplosionDamage = 85,
		Damage = 15,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = {}
	}
}