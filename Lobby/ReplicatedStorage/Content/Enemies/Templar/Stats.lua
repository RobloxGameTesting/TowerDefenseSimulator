local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Shield = 2000,
	HealthScale = 250,
	Speed = 2.5,
	MaxHealth = 6000,
	Defense = 40,
	Archived = true,
	Attributes = { Enum2.Modifier.StunImmune }
}