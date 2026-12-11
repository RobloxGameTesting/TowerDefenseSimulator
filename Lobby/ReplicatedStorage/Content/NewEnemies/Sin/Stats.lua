local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	MaxHealth = 400,
	Reward = 350,
	Attributes = { Enum2.Modifier.FireImmune }
}