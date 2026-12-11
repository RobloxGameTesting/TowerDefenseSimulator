local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 1.15,
	MaxHealth = 25000,
	Reward = 50000,
	RewardThreshold = 0.1,
	Attributes = { Enum2.Modifier.FreezeImmune },
	Archived = true
}