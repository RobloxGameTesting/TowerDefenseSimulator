local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Health = 3500,
		Defense = 25,
		Speed = 1.6,
		Cooldown = 8,
		Range = 32,
		Damage = 100,
		Detections = {
			[Enum2.StatusEffect.HiddenDetection] = true,
			[Enum2.StatusEffect.FlyingDetection] = true,
			[Enum2.StatusEffect.LeadDetection] = true
		},
		Attributes = {}
	}
}