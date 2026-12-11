local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules

local Enum2 = require(Modules.Enum)

return {
	DisplayName = "Echo of Grief",
	Description = "The Echo of Grief carries the mourning of every person Umbra’s army killed on its march, gathered into one body. Where the Echo of Guilt speaks for everything it holds, the Echo of Grief never says a word. It fights in silence until those who face it begin to feel the loss as if it were their own.",
	Scale = 1.1,
	MaxHealth = 135000,
	HealthPerDifficulty = { Act4 = 135000, Act4Easy = 45000 },
	Speed = 1.15,
	Reward = { Act4 = 97000, Act4Easy = 48500 },
	Range = 15,
	GlobalCooldown = 5,
	Attributes = { Enum2.Modifier.Boss },
	AttackInfo = {
		EnragedSpin = {
			Cooldown = 35,
			Radius = 12,
			UnitDamage = 100,
			Debuff = 20,
			DebuffDuration = 8,
			Windup = 1,
			DetectionRange = 15
		},
		ClawMarks = {
			Cooldown = 25,
			Windup = 2,
			DetectionRange = 15,
			UnitDamage = 250,
			StunDuration = 5,
			ShockwaveCount = 3,
			PathLength = 30,
			SpreadAngle = 30,
			ShockwaveWidth = 7,
			TravelSpeed = 20
		},
		CelestialPairs = {
			Cooldown = 55,
			SpawnInterval = 0.25,
			PathSpacing = 4,
			Spawns = { Artemis = 2, ["Black Hole"] = 2 }
		}
	}
}