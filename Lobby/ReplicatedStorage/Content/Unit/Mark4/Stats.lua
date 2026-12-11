local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		DisplayName = "Sigma Mark 4 with quad rockets",
		Range = 50,
		Health = 2500,
		Speed = 2,
		Cooldown = 0.1,
		Damage = 22,
		ExplosionRootDamage = 500,
		ExplosionDamage = 60,
		RocketSpeed = 50,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = {}
	}
}