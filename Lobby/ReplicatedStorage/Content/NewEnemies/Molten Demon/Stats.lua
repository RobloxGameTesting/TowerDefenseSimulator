local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Health = 160,
	Speed = 5.25,
	Scale = 1.2,
	Reward = { Molten = 175 },
	Attributes = { Enum2.Modifier.Hidden }
}