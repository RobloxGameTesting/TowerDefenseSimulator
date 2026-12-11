local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 6000,
	Speed = 1,
	MaxHealth = 100000,
	NoSpecial = true,
	Attributes = { Enum2.Modifier.ExplosionImmune, Enum2.Modifier.StunImmune, Enum2.Modifier.Boss },
	Archived = true,
	Removed = true
}