local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 5,
	Health = 70,
	HealthPerDifficulty = { Easy = 45, Hard = 70 },
	Reward = { Easy = 140, Hard = 175 },
	Attributes = { Enum2.Modifier.Flying },
	Range = 40,
	MinRange = 5,
	ExplosionRange = 6,
	UnitDamage = 100,
	FreezeTime = 1,
	ProjectileData = { velocity = 4, gravity = -1, dtMultiplier = 9 },
	Description = "The Performer leaps into the air to perform acrobatics. Their bodies are made of paper, making them light enough to stay airborne for extended periods of time. For entertainment, the Narrator will sometimes swat one out of the sky and watch the confetti fall to the floor. This always seems to give him a laugh."
}