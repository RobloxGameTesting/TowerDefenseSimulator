local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Hazardous",
	MaxHealth = 200,
	Defense = 50,
	Speed = 4.5,
	Reward = 250,
	Attributes = { Enum2.Modifier.FreezeImmune, Enum2.Modifier.StunImmune },
	Archived = true
}