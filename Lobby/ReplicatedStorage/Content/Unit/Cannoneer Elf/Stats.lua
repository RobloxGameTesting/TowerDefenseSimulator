local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Health = 20,
		Speed = 4,
		Range = 18,
		Cooldown = 0.5,
		Damage = 4,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = false },
		Attributes = { ProjectileSpeed = 35 }
	}
}