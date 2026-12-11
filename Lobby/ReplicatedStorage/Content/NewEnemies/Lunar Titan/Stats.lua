local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Scale = 1.05,
	Description = "Lunar Titans wear the same hand-forged blue plate as the Cobalt Guards, only far more of it, thick enough that bullets bounce off with ease. Each one towers over the knights around it, with a star of pale moonlight burning at the center of its chest. They take their time on the march. Nothing in their way has ever given them a reason to hurry, and even if something did, their armor is far too heavy to run in.",
	Speed = 2.65,
	MaxHealth = 850,
	Defense = 20,
	HealthPerDifficulty = {
		Act1 = 850,
		Act1Easy = 425,
		Act2 = 900,
		Act2Easy = 450,
		Act3 = 2500,
		Act3Easy = 1250,
		Act4 = 3600,
		Act4Easy = 1800
	},
	RewardThreshold = 0.25,
	Reward = {
		Act1 = 1275,
		Act1Easy = 635,
		Act2 = 500,
		Act2Easy = 250,
		Act3 = 3000,
		Act3Easy = 2000,
		Act4 = 4250,
		Act4Easy = 2125
	},
	Attributes = { Enum2.Modifier.Lead }
}