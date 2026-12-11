local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 60,
		Health = 1000,
		Speed = 2,
		Cooldown = 7,
		Damage = 375,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = false },
		Attributes = { ExplosionRadius = 4, SnowballSpeed = 15 }
	}
}