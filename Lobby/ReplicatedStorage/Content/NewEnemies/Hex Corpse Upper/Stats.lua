local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Split",
	Speed = 6.5,
	HealthPerDifficulty = {
		Act2Easy = 180,
		Act2 = 250,
		Act3Easy = 180,
		Act3 = 200,
		PollutedWasteland = 1250
	},
	MaxHealth = 250,
	Reward = {
		Act2Easy = 125,
		Act2 = 250,
		Act3Easy = 125,
		Act3 = 200,
		PollutedWasteland = 4500
	},
	Defense = 50,
	Time = 0.5,
	Attributes = { Enum2.Modifier.FireImmune }
}