local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 9,
	HealthPerDifficulty = {
		Baby = 60,
		Easy = 65,
		Normal = 65,
		Casual = 200,
		Intermediate = 125,
		Insane = 65,
		PVP = 65,
		PVP_lowRanks = 65,
		PVP_midRanks = 65,
		PVP_highRanks = 65,
		PlsDonateHard = 65,
		Badlands = 65,
		PollutedWasteland = 65,
		Trial = 400,
		Chapter1Mission8 = 600
	},
	MaxHealth = 65,
	Reward = {
		Easy = 40,
		Normal = 40,
		Casual = 100,
		Intermediate = 35,
		Insane = 40,
		PVP = 40,
		PlsDonateHard = 40,
		Badlands = 40,
		PollutedWasteland = 40,
		Trial = 200,
		Chapter1Mission8 = 225,
		Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune }
	}
}