local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3.5,
	MaxHealth = 250,
	Reward = 400,
	Attributes = { Enum2.Modifier.FreezeImmune },
	DisplayName = "Packed Ice"
}