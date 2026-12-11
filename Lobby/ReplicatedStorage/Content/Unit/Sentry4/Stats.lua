local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		ExplosionDamage = 75,
		ExplosionRadius = 3,
		Range = 24,
		Health = 1000,
		Lifetime = 60,
		Speed = 1.5,
		IgnoreCollisionDamage = true,
		Cooldown = 0.125,
		Damage = 3,
		Lifespan = 60,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = { SendTime = 1.75, ScrapCost = 340 }
	}
}