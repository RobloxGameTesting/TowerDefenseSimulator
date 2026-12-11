local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3,
	MaxHealth = 800,
	Reward = 1000,
	Defense = 20,
	UnitDamage = 100,
	StunTime = 0,
	StunRadius = 0,
	Attributes = { Enum2.Modifier.Flying, Enum2.Modifier.StunImmune }
}