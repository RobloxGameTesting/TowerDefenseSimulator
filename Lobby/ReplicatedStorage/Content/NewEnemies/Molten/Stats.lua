local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Health = 90,
	HealthPerDifficulty = { SummerHard = 200 },
	Defense = 25,
	Speed = 3.75,
	Reward = { Molten = 90, SummerHard = 100 },
	Attributes = { Enum2.Modifier.FireImmune, Enum2.Modifier.MoltenCorpse }
}