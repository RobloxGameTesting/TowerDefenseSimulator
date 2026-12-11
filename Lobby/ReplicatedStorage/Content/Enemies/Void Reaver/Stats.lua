local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 0.6,
	MaxHealth = 1200000,
	Attributes = { Enum2.Modifier.Boss },
	IsHardcore = true
}