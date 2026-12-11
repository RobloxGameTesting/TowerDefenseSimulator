local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		DisplayName = "Sigma Mark 3 (it has 2 miniguns)",
		Range = 35,
		Health = 1500,
		Speed = 2,
		Cooldown = 0.1,
		Damage = 10,
		ExplosionRootDamage = 350,
		ExplosionDamage = 60,
		RocketSpeed = 50,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = {}
	}
}