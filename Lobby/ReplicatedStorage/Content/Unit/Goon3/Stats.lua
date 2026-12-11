local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 20,
		Health = 275,
		Speed = 4,
		Cooldown = 0.12,
		Damage = 5,
		Lifespan = 150,
		Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
		Attributes = { AimDelay = 0.35, StandByTime = 3 }
	},
	Golden = {
		Range = 24,
		Health = 300,
		Speed = 4,
		Cooldown = 0.12,
		Damage = 6,
		Lifespan = 150,
		Detections = {
			[Enum2.StatusEffect.HiddenDetection] = true,
			[Enum2.StatusEffect.FlyingDetection] = true
		},
		Attributes = { AimDelay = 0, StandByTime = 3 }
	}
}