local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Defaults = {
			DisplayName = "Contractor",
			Health = 400,
			Speed = 3.5,
			Damage = 170,
			Range = 35,
			Cooldown = 2,
			Lifespan = 75,
			Detections = {
				[Enum2.StatusEffect.HiddenDetection] = true,
				[Enum2.StatusEffect.FlyingDetection] = true,
				[Enum2.StatusEffect.LeadDetection] = true
			},
			Attributes = { StandByTime = 4, WeaponDrawTime = 0.7 }
		},
		Upgrades = {}
	}
}