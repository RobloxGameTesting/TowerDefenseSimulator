local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 25,
		Health = 1500,
		Defense = 15,
		Speed = 4.5,
		Cooldown = 0.15,
		Damage = 10,
		ExplosionDamage = 550,
		ExplosionRadius = 6,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = {}
	}
}