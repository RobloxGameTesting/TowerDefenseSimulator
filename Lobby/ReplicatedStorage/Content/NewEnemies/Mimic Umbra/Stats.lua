local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	MaxHealth = 16000,
	Defense = 25,
	Reward = 25000,
	RewardThreshold = 0.25,
	Attributes = { Enum2.Modifier.FireImmune, Enum2.Modifier.StunImmune, Enum2.Modifier.MoltenCorpse },
	Archived = true
}