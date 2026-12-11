local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 150,
	Speed = 2,
	MaxHealth = 1600,
	Defense = 15,
	Attributes = { Enum2.Modifier.StunImmune },
	IsHardcore = true
}