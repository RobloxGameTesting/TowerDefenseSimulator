local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2.5,
	Defense = 50,
	MaxHealth = 800,
	Reward = 1000,
	Attributes = { Enum2.Modifier.Aggro },
	Archived = true
}