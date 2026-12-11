local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Scale = 1.15,
	Description = "Cobalt Guards were the sworn knights of Umbra's tower, serving beneath Penumbras as its first line of defense. Each one is covered in heavy hand-forged blue plate, thick enough that most weapons bounce right off. It’s hard to say if they are living or dead as they never seem to tire marching throughout the tower.",
	MaxHealth = 100,
	Defense = 20,
	HealthPerDifficulty = {
		Act1 = 100,
		Act1Easy = 20,
		Act2 = 120,
		Act2Easy = 40,
		Act3 = 250,
		Act3Easy = 125,
		Act4 = 100,
		Act4Easy = 50,
		NilZone2 = 80
	},
	ShieldPerDifficulty = { Act4 = 50, Act4Easy = 15 },
	Speed = 3.25,
	RewardThreshold = 0.5,
	Reward = {
		Act1 = 175,
		Act1Easy = 85,
		Act2 = 75,
		Act2Easy = 45,
		Act3 = 500,
		Act3Easy = 250,
		Act4 = 100,
		Act4Easy = 70,
		NilZone2 = 80
	},
	Attributes = { Enum2.Modifier.Lead }
}