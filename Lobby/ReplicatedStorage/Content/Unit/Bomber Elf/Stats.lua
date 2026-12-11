local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Health = 5,
		Speed = 12,
		Range = 3,
		Cooldown = 0,
		Damage = 45,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = false },
		Attributes = { ExplosionRadius = 5 }
	}
}