local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 250,
	Speed = 2,
	MaxHealth = 8000,
	Attributes = { Enum2.Modifier.FreezeImmune, Enum2.Modifier.StunImmune }
}