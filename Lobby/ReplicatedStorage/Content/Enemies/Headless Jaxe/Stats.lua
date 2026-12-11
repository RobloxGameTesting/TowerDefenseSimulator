local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2,
	MaxHealth = 9999,
	Attributes = { Enum2.Modifier.FreezeImmune, Enum2.Modifier.Boss },
	Archived = true
}