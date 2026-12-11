local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 7,
	MaxHealth = 180,
	Attributes = { Enum2.Modifier.StunImmune }
}