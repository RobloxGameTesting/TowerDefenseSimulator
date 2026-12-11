local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Shield = 600,
	Speed = 4.25,
	MaxHealth = 250,
	Attributes = { Enum2.Modifier.Flying, Enum2.Modifier.Lead },
	IsHardcore = true
}