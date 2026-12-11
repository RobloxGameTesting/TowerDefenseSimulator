local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Defaults = {
			DisplayName = "Guardian Elf",
			Health = 50,
			Speed = 8,
			Range = 7,
			Cooldown = 0.5,
			Damage = 18,
			Defense = 0,
			Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
			Attributes = {}
		},
		Upgrades = {
			{ Health = 75, Damage = 28, Cooldown = 0.5, Defense = 30 }
		}
	}
}