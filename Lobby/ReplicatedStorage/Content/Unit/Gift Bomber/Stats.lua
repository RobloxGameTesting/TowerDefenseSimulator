local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Health = 500,
		Speed = 3,
		Range = 25,
		Cooldown = 2,
		Damage = 60,
		Detections = {
			[Enum2.StatusEffect.HiddenDetection] = true,
			[Enum2.StatusEffect.FlyingDetection] = true
		},
		Attributes = { ExplosionRadius = 4.5 }
	}
}