local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Defaults = {
			DisplayName = "Bouncer",
			Health = 500,
			Speed = 5,
			Damage = 25,
			Range = 8,
			Cooldown = 0.5,
			Defense = 0,
			Lifespan = 75,
			Detections = {
				[Enum2.StatusEffect.LeadDetection] = true,
				[Enum2.StatusEffect.HiddenDetection] = true
			},
			Attributes = { StandByTime = 3 }
		},
		Upgrades = {
			{ Health = 750, Defense = 10, Damage = 35 },
			{ Health = 1000, Defense = 15, Damage = 40, Range = 8.5 }
		}
	}
}