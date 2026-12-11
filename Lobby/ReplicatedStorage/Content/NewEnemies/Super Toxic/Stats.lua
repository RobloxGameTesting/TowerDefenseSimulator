local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Scale = 1.3,
	Speed = 3,
	MaxHealth = 85000,
	Defense = 15,
	Reward = 45000,
	RewardThreshold = 0.1,
	Attributes = { Enum2.Modifier.MoltenCorpse, Enum2.Modifier.FreezeImmune },
	Archived = true
}