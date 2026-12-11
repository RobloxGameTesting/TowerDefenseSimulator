local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 18,
		ScrapCost = 16,
		Health = 20,
		Lifetime = 30,
		Speed = 1.25,
		IgnoreCollisionDamage = true,
		HitboxIgnoredParts = { "Bullet" },
		Cooldown = 0.45,
		Damage = 2,
		Lifespan = 20,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = false },
		Attributes = { SendTime = 1.25, ScrapCost = 16 }
	}
}