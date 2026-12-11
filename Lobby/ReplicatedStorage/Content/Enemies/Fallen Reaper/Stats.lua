local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3,
	MaxHealth = 600,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.StunImmune },
	IsHardcore = true
}