local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 0,
	Speed = 8,
	MaxHealth = 2500,
	Attributes = { Enum2.Modifier.StunImmune },
	IsHardcore = true
}