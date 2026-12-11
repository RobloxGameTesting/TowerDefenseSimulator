local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 25,
		Health = 50,
		Speed = 4,
		Cooldown = 0.2,
		Damage = 2,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = {}
	},
	Golden = {
		Range = 25,
		Health = 50,
		Speed = 4,
		Cooldown = 0.15,
		Damage = 4,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = {}
	}
}