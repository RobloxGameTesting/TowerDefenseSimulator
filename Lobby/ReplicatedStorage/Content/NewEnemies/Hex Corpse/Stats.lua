local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Splitter",
	Speed = 5,
	HealthPerDifficulty = {
		Act2Easy = 125,
		Act2 = 250,
		Act3Easy = 125,
		Act3 = 200,
		PollutedWasteland = 2500
	},
	MaxHealth = 250,
	ReviveHealth = 800,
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