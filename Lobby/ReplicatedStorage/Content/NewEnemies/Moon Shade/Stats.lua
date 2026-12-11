local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Scale = 1.85,
	MaxHealth = 9000,
	HealthPerDifficulty = {
		Act2 = 8000,
		Act2Easy = 3500,
		Act3 = 10000,
		Act3Easy = 5000,
		Act4 = 8500,
		Act4Easy = 4250
	},
	Speed = 2.35,
	Range = 20,
	RewardThreshold = 0.2,
	Reward = {
		Act2 = 4000,
		Act2Easy = 2500,
		Act3 = 15000,
		Act3Easy = 9000,
		Act4 = 9000,
		Act4Easy = 5600
	},
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	BuffRadius = 6,
	CastTime = 1.5,
	AbilityCooldown = 12,
	ModifiersGiven = { Enum2.Modifier.HealthRegen, Enum2.Modifier.Blessed },
	Description = "Moon Shades are pieces of the moon’s shadow given form. They serve as support in Umbra’s army, lending their magic to the soldiers around them and strengthening them for her wars. Away from battle, they step out into the moonlight to bask in its glow and practice their spells. In an age when anyone with magic hid it to stay alive, the Moon Shades never once tried to hide theirs."
}