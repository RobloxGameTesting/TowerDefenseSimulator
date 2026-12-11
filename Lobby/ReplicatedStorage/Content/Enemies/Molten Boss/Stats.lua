local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 2500,
	Speed = 1,
	MaxHealth = 70000,
	Attributes = { Enum2.Modifier.Boss, Enum2.Modifier.FireImmune }
}