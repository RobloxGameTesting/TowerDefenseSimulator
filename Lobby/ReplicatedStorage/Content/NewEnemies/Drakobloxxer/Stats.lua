local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Stats = {
	MaxHealth = 1250000,
	HealthPerDifficulty = { Act3Easy = 250000, Act3 = 1250000 },
	Speed = 1,
	Reward = { Act3 = 5000000, Act3Easy = 500000 },
	DisplayName = "Primordial Drakobloxxer",
	RewardThreshold = { Act3 = 0.025, Act3Easy = 0.05 },
	Attributes = { Enum2.Modifier.Boss, Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	Defense = 10,
	GlobalAttackCooldown = 12,
	Phase2Stats = { Speed = 1.5, GlobalAttackCooldown = 8 },
	HealthPhase2 = 0.5,
	LaneSwitchOffset = 2,
	LaneSwitch = { 65, 120, 160 },
	AttackData = 0
}

local unknownBoss = {
	Name = "Unknown Boss",
	Chance = 20,
	Amount = 1,
	RandomModifiers = { [Enum2.Modifier.Nimble] = true, [Enum2.Modifier.HealthRegen] = true },
	Modifiers = 0,
	Stats = 0
}

local set = { [Enum2.Modifier.Aggro] = true, [Enum2.Modifier.Bloated] = true }
unknownBoss.Modifiers = set

unknownBoss.Stats = { Health = 2000 }
Stats.AttackData = {
	["Nightmare Tear"] = {
		PathDistanceDevide = 2,
		AmountSpawns = 5,
		DistanceSpawnAhead = 15,
		Spawns = {
			unknownBoss,
			{
				Name = "Unknown Small",
				Chance = 40,
				Amount = 1,
				RandomModifiers = {},
				Modifiers = { [Enum2.Modifier.Aggro] = true, [Enum2.Modifier.Bloated] = true },
				Stats = { Health = 2000 }
			},
			{
				Name = "Unknown Small",
				Chance = 20,
				Amount = 1,
				RandomModifiers = {},
				Modifiers = { [Enum2.Modifier.Aggro] = true, [Enum2.Modifier.Bloated] = true },
				Stats = { Health = 2000 }
			}
		},
		Cooldown = 40,
		StartCooldown = 30,
		PhaseAllowed = 2
	},
	["Enemy Summon"] = {
		Cooldown = 30,
		StartCooldown = 10,
		Spawns = {
			{ Name = "Unknown Boss", Amount = 2, Delay = 0.5, Modifiers = {} }
		},
		PhaseAllowed = 1
	},
	["Nightmare Blast"] = {
		Cooldown = 50,
		StartCooldown = 40,
		TowerStunDuration = 5,
		UnitDamage = 2100,
		Radius = 50,
		PhaseAllowed = 1
	},
	["Super Dupa Laser"] = {
		Cooldown = 30,
		StartCooldown = 20,
		Y = 20,
		LifeTime = 4,
		RotationSpeed = 180,
		Range = 90,
		UnitDamage = 300,
		TowerStunDuration = 6,
		Size = 10,
		PhaseAllowed = 2
	},
	["Nightmare Storm"] = {
		Cooldown = 35,
		StartCooldown = 10,
		CoolDownDuration = 10,
		Amount = 60,
		PhaseAllowed = 1
	}
}
return Stats