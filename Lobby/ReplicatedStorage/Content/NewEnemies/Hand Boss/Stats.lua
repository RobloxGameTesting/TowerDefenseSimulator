local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 1.5,
	MaxHealth = 300000,
	Attributes = { Enum2.Modifier.Boss, Enum2.Modifier.StunImmune, Enum2.Modifier.Ignore }
}