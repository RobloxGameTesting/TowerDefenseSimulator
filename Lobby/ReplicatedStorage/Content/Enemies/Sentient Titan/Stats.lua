local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2,
	MaxHealth = 4000,
	NoSpecial = true,
	Attributes = { Enum2.Modifier.Boss },
	Archived = true
}