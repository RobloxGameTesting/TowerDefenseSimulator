local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 10,
		Health = 400000,
		Speed = 1.2,
		Cooldown = 0.6,
		Damage = 1500,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = {}
	}
}