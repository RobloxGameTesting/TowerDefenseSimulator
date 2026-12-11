local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2.5,
	MaxHealth = 2400,
	Defense = 50,
	Attributes = { Enum2.Modifier.StunImmune },
	Archived = true
}