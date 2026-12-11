local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2.75,
	MaxHealth = 75,
	Attributes = { Enum2.Modifier.Lead },
	Archived = true
}