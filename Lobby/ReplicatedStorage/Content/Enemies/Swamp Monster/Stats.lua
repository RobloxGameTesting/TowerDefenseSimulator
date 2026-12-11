local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 1.35,
	MaxHealth = 65000,
	Attributes = { Enum2.Modifier.FreezeImmune, Enum2.Modifier.Boss },
	Archived = true
}