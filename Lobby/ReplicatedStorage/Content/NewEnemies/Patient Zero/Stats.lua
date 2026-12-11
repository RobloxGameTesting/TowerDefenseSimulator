local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local v = GameState.Difficulty == "Casual"

local Boss = Enum2.Modifier.Boss
local StunImmune = Enum2.Modifier.StunImmune
local freezeImmune

if not v then
	freezeImmune = Enum2.Modifier.FreezeImmune or nil
end

local v2

if not v then
	v2 = Enum2.Modifier.FireImmune or nil
end

return {
	Speed = 1,
	MaxHealth = 100000,
	HealthPerDifficulty = {
		Casual = 60000,
		Intermediate = 100000,
		PVP_midRanks = 50000,
		SummerMedium = 25000
	},
	HealthRegenRate = 1.5,
	HealthRegenAmount = 5,
	HealRadius = 10,
	RewardThreshold = 0.025,
	HealthScale = 1000,
	Reward = { Casual = 200000, Intermediate = 160000, SummerMedium = 80000 },
	Defense = 20,
	AttackInfo = {
		Flask = {
			CoolDown = 30,
			StudsAhead = 6,
			ProjectileData = { dtMultiplier = 6, Gravity = -1, Velocity = 2 }
		},
		EnemySpawn = {
			CoolDown = 45,
			Amount = 5,
			Data = {
				Casual = {
					{ Name = "Hazmats", Percent = 20 },
					{ Name = "Normal Boss", Percent = 50 },
					{ Name = "Enraged", Percent = 30 }
				},
				Intermediate = {
					{ Name = "Living Experiment", Percent = 100 },
					{ Name = "Boomer", Percent = 100 },
					{ Name = "Ghoul", Percent = 100 },
					{ Name = "Speedy Boss", Percent = 100 }
				}
			}
		},
		Stomp = {
			CoolDown = 55,
			StunDelay = { min = 5, max = 5 },
			StunRadius = 30,
			UnitDamage = 400
		},
		Toxic = {
			CoolDown = 45,
			StunDelay = { min = 10, max = 10 },
			StunRadius = 5,
			CheckRange = 28,
			UnitDamage = 500,
			Amount = 4,
			ProjectileData = { dtMultiplier = 5, Gravity = -2, Velocity = 4 }
		}
	},
	Attributes = { Boss, StunImmune, freezeImmune, v2 }
}