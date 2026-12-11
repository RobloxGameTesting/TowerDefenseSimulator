local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 7,
	Health = 300,
	Shield = 150,
	Reward = 700,
	Attributes = { Enum2.Modifier.Lead }
}