local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Lurker",
	Speed = 4,
	MaxHealth = 400,
	Defense = 50,
	Reward = 350,
	Attributes = { Enum2.Modifier.Hidden }
}