local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3.5,
	MaxHealth = 5000,
	Defense = 20,
	Attributes = { Enum2.Modifier.StunImmune },
	Archived = true
}