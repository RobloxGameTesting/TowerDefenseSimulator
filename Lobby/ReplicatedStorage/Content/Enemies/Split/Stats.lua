local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Price = 1000,
	Speed = 6,
	MaxHealth = 1000,
	HealthScale = 50,
	Attributes = { Enum2.Modifier.StunImmune },
	Archived = true,
	Removed = true
}