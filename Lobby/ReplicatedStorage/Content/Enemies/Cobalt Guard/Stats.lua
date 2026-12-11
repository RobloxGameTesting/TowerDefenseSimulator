local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Shield = 250,
	Health = 500,
	Defense = 50,
	Speed = 5,
	Attributes = { Enum2.Modifier.Hidden },
	Archived = true
}