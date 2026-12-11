local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Shield = 500,
	MaxHealth = 1800,
	Reward = 5000,
	Speed = 2.5,
	Defense = 60,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	Archived = true
}