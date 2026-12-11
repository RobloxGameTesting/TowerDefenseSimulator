local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 5,
	Speed = 12,
	MaxHealth = 200,
	Attributes = { Enum2.Modifier.StunImmune }
}