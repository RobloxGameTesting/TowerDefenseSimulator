local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Shield = 3000,
	Speed = 2.5,
	MaxHealth = 5000,
	Defense = 80,
	Attributes = { Enum2.Modifier.StunImmune },
	IsHardcore = true
}