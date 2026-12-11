local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3,
	MaxHealth = 500,
	NoBurn = true,
	NoImmune = true,
	Defense = 25,
	Attributes = { Enum2.Modifier.Hidden, Enum2.Modifier.ExplosionImmune, Enum2.Modifier.Ghost },
	Archived = true
}