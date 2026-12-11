local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Defaults = {
			DisplayName = "Body Guard",
			Health = 400,
			Speed = 3.5,
			Damage = 4,
			Range = 18,
			Cooldown = 0.1,
			Lifespan = 60,
			IgnoreCollisionDamage = true,
			Detections = { [Enum2.StatusEffect.HiddenDetection] = true }
		},
		Upgrades = {
			{
				Health = 600,
				Damage = 7,
				Detections = {
					[Enum2.StatusEffect.HiddenDetection] = true,
					[Enum2.StatusEffect.FlyingDetection] = true
				}
			},
			{
				Health = 1000,
				Damage = 10,
				Range = 20,
				Lifespan = 80,
				Detections = {
					[Enum2.StatusEffect.HiddenDetection] = true,
					[Enum2.StatusEffect.FlyingDetection] = false
				}
			}
		}
	}
}