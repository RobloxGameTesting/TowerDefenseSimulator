local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3.5,
	MaxHealth = 30,
	Attributes = { Enum2.Modifier.Hidden, Enum2.Modifier.Ghost },
	Archived = true
}