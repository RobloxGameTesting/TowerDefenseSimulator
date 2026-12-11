local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		DisplayName = "Sigma Mark 5 = PURE AURA",
		Range = 50,
		Health = 10000,
		Defense = 30,
		Speed = 2,
		Cooldown = 0.1,
		Damage = 34,
		ExplosionRootDamage = 2000,
		ExplosionDamage = 60,
		RocketSpeed = 70,
		Detections = {
			[Enum2.StatusEffect.HiddenDetection] = true,
			[Enum2.StatusEffect.FlyingDetection] = true
		},
		Attributes = {}
	}
}