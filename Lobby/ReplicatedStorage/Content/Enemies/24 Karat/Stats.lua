local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 5,
	MaxHealth = 1600,
	Attributes = { Enum2.Modifier.ExplosionImmune, Enum2.Modifier.StunImmune },
	Archived = true,
	Removed = true
}