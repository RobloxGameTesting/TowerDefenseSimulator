local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "The Lunar Servants were two of the King’s personal guards, and they had watched the prince grow up within the castle walls. When he came for his parents on the night it burned, they could not bring themselves to harm him. Penumbras, however, did not hesitate. He slew them both and walked past their bodies to the King’s door. Sadly, whatever is left of them has forgotten the boy entirely.",
	Scale = 1.25,
	Speed = 2,
	MaxHealth = 90000,
	HealthPerDifficulty = { Act4 = 90000, Act4Easy = 40000 },
	Reward = { Act4 = 85000, Act4Easy = 45000 },
	DeathDuration = 3,
	AttackCooldown = 2,
	WalkAnimationSpeed = 2,
	Attributes = { Enum2.Modifier.Boss },
	Moveset = {
		StaffThrow = {
			InitialCooldown = 5,
			Cooldown = 17.5,
			Range = 20,
			BounceRange = 12,
			MinBounces = 1,
			MaxBounces = 5,
			HitRadius = 2.5,
			WindupTime = 1.4,
			HopTime = 0.25,
			ReturnTime = 0.35,
			Duration = 3.2,
			StunDuration = 2,
			UnitDamage = 1000
		},
		Summon = {
			InitialCooldown = 12,
			Cooldown = 25,
			WindupTime = 1.2,
			Duration = 2.4,
			SpawnDistance = 6,
			SpawnRadius = 4,
			SpawnSpacing = 0.2,
			SpawnSpread = 1.1,
			SpawnInterval = 0.15,
			Spawns = {
				{ Name = "Moon Shade", Count = 1 },
				{ Name = "Artemis", Count = 3 },
				{ Name = "Astral Spore", Count = 6 }
			}
		}
	}
}