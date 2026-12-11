local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 15000,
	Speed = 1.5,
	MaxHealth = 150000,
	Summon = { InitialCooldown = 5 },
	Attributes = { Enum2.Modifier.Boss, Enum2.Modifier.StunImmune }
}