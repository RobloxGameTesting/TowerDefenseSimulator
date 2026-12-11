local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 1000,
	Speed = 1,
	MaxHealth = 40000,
	Attributes = { Enum2.Modifier.Boss, Enum2.Modifier.StunImmune }
}