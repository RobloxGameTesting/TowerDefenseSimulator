local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 35,
		Health = 3250,
		Speed = 3,
		MissileTime = 4,
		ExplosionRadius = 3.75,
		ExplosionDamage = 450,
		Cooldown = 0.15,
		Damage = 25,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = {}
	}
}