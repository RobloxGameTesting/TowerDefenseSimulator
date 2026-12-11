local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2,
	MaxHealth = 2000,
	Reward = 4000,
	Attributes = { Enum2.Modifier.StunImmune },
	Archived = true
}