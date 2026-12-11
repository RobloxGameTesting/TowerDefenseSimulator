local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "SUPER MEGA LEAD BALLOON",
	Shield = 1,
	Speed = 0.5,
	MaxHealth = 99999999999999,
	Attributes = { Enum2.Modifier.Flying },
	Reward = 1000
}