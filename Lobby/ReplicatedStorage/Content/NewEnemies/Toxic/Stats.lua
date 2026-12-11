local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	MaxHealth = 1000,
	Speed = 6,
	Reward = 750,
	Attributes = { Enum2.Modifier.MoltenCorpse },
	Archived = true
}