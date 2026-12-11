local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 6,
	MaxHealth = 1500,
	Reward = 1500,
	Attributes = { Enum2.Modifier.Hidden }
}