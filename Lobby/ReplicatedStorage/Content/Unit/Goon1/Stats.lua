local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Default = {
		Range = 17,
		Health = 30,
		Speed = 4,
		Cooldown = 0.6,
		Damage = 3,
		Lifespan = 200,
		Detections = { [Enum2.StatusEffect.FlyingDetection] = true },
		Attributes = { AimDelay = 0, StandByTime = 3 }
	},
	Golden = {
		Range = 17,
		Health = 40,
		Speed = 4,
		Cooldown = 0.6,
		Damage = 4,
		Lifespan = 200,
		Detections = { [Enum2.StatusEffect.FlyingDetection] = true },
		Attributes = { AimDelay = 0, StandByTime = 3 }
	}
}