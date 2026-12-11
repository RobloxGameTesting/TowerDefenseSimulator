local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2.5,
	MaxHealth = 6500,
	Reward = 4500,
	Defense = 0,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FireImmune }
}