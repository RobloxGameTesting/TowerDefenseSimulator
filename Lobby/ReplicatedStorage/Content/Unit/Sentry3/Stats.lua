local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 22,
		ScrapCost = 150,
		Health = 750,
		Lifespan = 45,
		Speed = 1.25,
		IgnoreCollisionDamage = true,
		Cooldown = 0.15,
		Damage = 3,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = { SendTime = 1.75, ScrapCost = 150 }
	}
}