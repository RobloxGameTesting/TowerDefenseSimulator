local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 6,
	MaxHealth = 750,
	Reward = 800,
	Attributes = { Enum2.Modifier.Hidden }
}