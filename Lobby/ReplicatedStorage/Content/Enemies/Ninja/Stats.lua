local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 5,
	MaxHealth = 25,
	Attributes = { Enum2.Modifier.Hidden },
	Archived = true
}