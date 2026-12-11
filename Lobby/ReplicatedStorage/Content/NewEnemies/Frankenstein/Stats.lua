local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 1.75,
	MaxHealth = 2800,
	Reward = 3000,
	Defense = 35,
	Attributes = { Enum2.Modifier.StunImmune }
}