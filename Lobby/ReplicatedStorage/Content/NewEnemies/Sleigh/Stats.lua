local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3,
	MaxHealth = 900,
	Reward = 300,
	Defense = 35,
	Attributes = { Enum2.Modifier.Flying },
	Archived = true
}