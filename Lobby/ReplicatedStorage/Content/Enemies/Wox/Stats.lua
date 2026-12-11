local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	HealthScale = 15000,
	Speed = 1.1,
	MaxHealth = 450000,
	Attributes = { Enum2.Modifier.Boss },
	Archived = true
}