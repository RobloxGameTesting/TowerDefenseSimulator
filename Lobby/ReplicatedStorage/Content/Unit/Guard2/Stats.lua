local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 20,
		Health = 10,
		Speed = 4,
		Cooldown = 0.5,
		Damage = 2,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = {}
	},
	Golden = {
		Range = 20,
		Health = 10,
		Speed = 4,
		Cooldown = 0.3,
		Damage = 3,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = {}
	}
}