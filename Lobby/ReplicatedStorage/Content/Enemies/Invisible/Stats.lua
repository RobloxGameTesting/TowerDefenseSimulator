local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 5,
	MaxHealth = 22,
	Attributes = { Enum2.Modifier.Hidden },
	IsHardcore = true
}