local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 5,
		Health = 100,
		Speed = 6,
		Cooldown = 0,
		Damage = 0,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = false },
		Attributes = {}
	}
}