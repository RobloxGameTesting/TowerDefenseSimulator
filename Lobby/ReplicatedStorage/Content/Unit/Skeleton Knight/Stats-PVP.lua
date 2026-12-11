local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Health = 250,
		Speed = 3.5,
		Range = 6,
		Cooldown = 0.65,
		Damage = 87,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = {}
	}
}