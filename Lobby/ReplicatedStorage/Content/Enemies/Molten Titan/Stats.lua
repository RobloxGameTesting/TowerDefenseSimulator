local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 1.5,
	MaxHealth = 3500,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FireImmune }
}