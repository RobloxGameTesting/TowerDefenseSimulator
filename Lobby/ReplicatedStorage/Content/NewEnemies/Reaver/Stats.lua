local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	Health = 200,
	HealthPerDifficulty = { PollutedWasteland = 1500, SummerMedium = 400 },
	Reward = { PollutedWasteland = 2000, Intermediate = 200, SummerMedium = 350 },
	Defense = 125,
	Attributes = {}
}