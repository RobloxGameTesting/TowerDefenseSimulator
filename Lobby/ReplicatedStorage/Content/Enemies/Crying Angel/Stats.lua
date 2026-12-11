local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 5,
	MaxHealth = 500,
	Attributes = { Enum2.Modifier.Flying },
	Archived = true
}