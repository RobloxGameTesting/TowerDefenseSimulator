local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	MaxHealth = 500,
	Shield = 750,
	Attributes = { Enum2.Modifier.Flying, Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune }
}