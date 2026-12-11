local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Shield = 1000,
	Speed = 2.5,
	MaxHealth = 6000,
	Attributes = { Enum2.Modifier.StunImmune },
	IsHardcore = true
}