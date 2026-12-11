local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	MaxHealth = 60,
	Attributes = { Enum2.Modifier.StunImmune },
	IsHardcore = true
}