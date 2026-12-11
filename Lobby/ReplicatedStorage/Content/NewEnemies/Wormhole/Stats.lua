local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "A wormhole created by Umbra that summons enemies until destroyed.",
	MaxHealth = 20000,
	HealthPerDifficulty = { Act4 = 20000, Act4Easy = 10000 },
	Speed = 0,
	Unconvertible = true,
	FirstSpawnDelay = 0.6,
	SpawnInterval = 22.5,
	SpawnSpacing = 0.75,
	SpawnInvincibleTime = 0.25,
	Waves = {
		{
			{ Content = "Black Hole", Amount = 1 },
			{ Content = "Super Nova", Amount = 1 },
			{ Content = "Meteorite", Amount = 4 },
			{ Content = "Trailblazer", Amount = 3 },
			{ Content = "Huntress", Amount = 7 }
		}
	},
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune }
}