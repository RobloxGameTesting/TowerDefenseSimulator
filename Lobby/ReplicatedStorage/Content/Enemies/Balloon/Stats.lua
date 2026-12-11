local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Shield = 10,
	Speed = 5,
	MaxHealth = 15,
	Attributes = { Enum2.Modifier.Flying },
	IsHardcore = true
}