local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Description = "Of everything the tower has pulled from Umbra’s memory, the Astral Spore is the strangest. Its body is dark blue stone, and a glowing question mark sits at the center of its chest. Perhaps she never learned what it was, but there is no telling what is going on inside one of these enemies until it is broken.",
	Speed = 3.25,
	Health = 175,
	HealthPerDifficulty = {
		Act2 = 225,
		Act2Easy = 100,
		Act3 = 225,
		Act3Easy = 110,
		Act4 = 700,
		Act4Easy = 350
	},
	Reward = {
		Act2 = 120,
		Act2Easy = 60,
		Act3 = 350,
		Act3Easy = 175,
		Act4 = 700,
		Act4Easy = 350
	},
	Scale = 1.15,
	Attributes = {},
	Amount = NumberRange.new(3, 3),
	SpawnData = {
		chances = { common = 20, uncommon = 25, rare = 15 },
		spawns = {
			common = { "Lunar Shard" },
			uncommon = { "Solar Shard" },
			rare = { "Cherub" }
		},
		Attributes = { Enum2.Modifier.StunImmune }
	}
}