local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		DisplayName = "Sigma Mark 1 With a Rocket",
		Range = 30,
		Health = 500,
		Speed = 2,
		Cooldown = 0.2,
		Damage = 10,
		ExplosionRootDamage = 150,
		ExplosionDamage = 25,
		RocketSpeed = 50,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = {}
	}
}