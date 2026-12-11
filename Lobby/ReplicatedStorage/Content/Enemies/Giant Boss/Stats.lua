local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 150,
	Speed = 1.35,
	MaxHealth = 2000,
	Defense = 40,
	Attributes = { Enum2.Modifier.StunImmune }
}