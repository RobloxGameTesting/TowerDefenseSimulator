local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 6,
	MaxHealth = 200,
	Reward = 400,
	Attributes = { Enum2.Modifier.MoltenCorpse },
	Archived = true
}