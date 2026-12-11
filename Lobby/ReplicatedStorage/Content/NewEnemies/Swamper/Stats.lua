local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2,
	MaxHealth = 500,
	Reward = 700,
	Defense = 25,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune }
}