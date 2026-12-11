local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Shield = 200,
	Speed = 2.35,
	MaxHealth = 400,
	Attributes = { Enum2.Modifier.Lead },
	Archived = true
}