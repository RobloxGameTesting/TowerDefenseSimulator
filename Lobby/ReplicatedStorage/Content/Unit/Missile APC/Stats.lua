local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 25,
		Health = 300,
		Speed = 4,
		ExplosionRadius = 5,
		Cooldown = 2,
		ExplosionDamage = 40,
		Detections = {
			[Enum2.StatusEffect.HiddenDetection] = true,
			[Enum2.StatusEffect.FlyingDetection] = false
		},
		Attributes = {}
	}
}