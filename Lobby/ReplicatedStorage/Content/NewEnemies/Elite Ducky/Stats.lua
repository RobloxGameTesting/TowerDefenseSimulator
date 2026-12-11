local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Elite Ducky has achieved the highest merits one could receive in training and serves as a shining example for other ducklings. Military Ducky especially looks up to Elite Ducky for his resolve and determination in the army. Such loyalty is admirable, so much so that even Mega Ducky has taken notice.",
	Speed = 4,
	HealthPerDifficulty = { Hard = 250, Easy = 125 },
	MaxHealth = 400,
	Defense = 0,
	Reward = { Hard = 375, Easy = 375 },
	Attributes = { Enum2.Modifier.FreezeImmune, Enum2.Modifier.StunImmune }
}