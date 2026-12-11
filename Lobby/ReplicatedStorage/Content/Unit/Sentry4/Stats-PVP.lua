local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		ExplosionDamage = 28,
		Range = 24,
		Health = 250,
		Lifetime = 60,
		Speed = 1.5,
		IgnoreCollisionDamage = true,
		Cooldown = 0.1,
		Damage = 8,
		Lifespan = 60,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = { SendTime = 1.75, ScrapCost = 250 }
	}
}