local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 1.25,
	MaxHealth = 1250,
	Reward = 0,
	Attributes = { Enum2.Modifier.Boss, Enum2.Modifier.StunImmune },
	Removed = true
}