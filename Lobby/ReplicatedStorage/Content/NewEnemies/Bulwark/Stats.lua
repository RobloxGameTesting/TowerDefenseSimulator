local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Health = 6000,
	Speed = 2.25,
	Reward = { Molten = 6000, SummerHard = 6000 },
	RewardThreshold = 0.5,
	Attributes = { Enum2.Modifier.StunImmune }
}