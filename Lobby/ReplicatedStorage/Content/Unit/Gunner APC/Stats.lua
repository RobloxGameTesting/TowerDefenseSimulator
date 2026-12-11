local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 30,
		Health = 200,
		Speed = 4,
		Damage = 7,
		Cooldown = 0.2,
		Detections = {
			[Enum2.StatusEffect.HiddenDetection] = true,
			[Enum2.StatusEffect.FlyingDetection] = true
		}
	}
}