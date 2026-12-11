local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 15000,
	Speed = 0.8,
	MaxHealth = 600000,
	Attributes = { Enum2.Modifier.Boss },
	Archived = true
}