local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 20,
		ScrapCost = 32,
		Health = 400,
		Lifetime = 30,
		Speed = 1.25,
		IgnoreCollisionDamage = true,
		Cooldown = 0.2,
		Damage = 1,
		Lifespan = 30,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = { SendTime = 1.5, ScrapCost = 32 }
	}
}