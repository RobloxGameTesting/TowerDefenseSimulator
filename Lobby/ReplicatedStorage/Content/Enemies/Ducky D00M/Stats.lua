local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	MaxHealth = 250000,
	Attributes = { Enum2.Modifier.Boss, Enum2.Modifier.StunImmune },
	Archived = true
}