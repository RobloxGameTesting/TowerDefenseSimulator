local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2.5,
	HealthPerDifficulty = {
		Intermediate = 2400,
		PVP_midRanks = 3000,
		SummerMedium = 3250,
		Trial = 3000
	},
	MaxHealth = 1800,
	RewardThreshold = 0.25,
	Reward = { Intermediate = 3400, PVP_midRanks = 2500, SummerMedium = 3000, Trial = 1200 },
	Defense = 30,
	Attributes = {},
	ControllerStats = { healRadius = 7, healRate = 0.35 }
}