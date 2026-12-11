local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		DisplayName = "Sigma Mark 2 (it has a minigun)",
		Range = 35,
		Health = 1000,
		Speed = 2,
		Cooldown = 0.15,
		Damage = 12,
		ExplosionRootDamage = 200,
		ExplosionDamage = 40,
		RocketSpeed = 50,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = {}
	}
}