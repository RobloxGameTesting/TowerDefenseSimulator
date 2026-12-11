local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Health = 1300,
		Speed = 3.5,
		Range = 2,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = false },
		Attributes = {}
	}
}