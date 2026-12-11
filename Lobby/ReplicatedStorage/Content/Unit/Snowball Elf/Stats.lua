local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Health = 15,
		Speed = 6,
		Range = 17,
		Cooldown = 2,
		Damage = 4,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = false },
		Attributes = {}
	}
}