local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3,
	MaxHealth = 4000,
	NoImmune = true,
	Attributes = { Enum2.Modifier.Hidden, Enum2.Modifier.Ghost },
	IsHardcore = true
}