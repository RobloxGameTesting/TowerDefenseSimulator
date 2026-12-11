local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 7,
	MaxHealth = 800,
	NoImmune = true,
	Attributes = { Enum2.Modifier.Hidden, Enum2.Modifier.Ghost },
	IsHardcore = true
}