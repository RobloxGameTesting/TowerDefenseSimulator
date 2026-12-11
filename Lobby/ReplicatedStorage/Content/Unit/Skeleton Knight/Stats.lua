local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Health = 300,
		Defense = 15,
		Speed = 3.3,
		Range = 6,
		Cooldown = 0.7,
		Damage = 70,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = {}
	}
}