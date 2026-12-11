local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Shield = 400,
	Speed = 10,
	MaxHealth = 500,
	HealthScale = 20,
	Attributes = { Enum2.Modifier.StunImmune }
}