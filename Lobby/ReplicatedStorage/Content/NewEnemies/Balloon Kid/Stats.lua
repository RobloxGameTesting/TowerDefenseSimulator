local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	MaxHealth = 500,
	Shield = 750,
	Reward = 1500,
	Attributes = { Enum2.Modifier.Flying, Enum2.Modifier.FreezeImmune }
}