local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 1.5,
	MaxHealth = 150000,
	Reward = 75000,
	RewardThreshold = 0.01,
	Attributes = { Enum2.Modifier.Boss, Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	ControllerStats = {
		SlamUnitDamage = 500,
		StunSlowdownTimeModifier = 0.5,
		SlamStunTime = NumberRange.new(6, 10),
		AttackRange = 40,
		AttackRate = 15,
		EnemySpawnAmount = NumberRange.new(4, 7),
		EnemySpawnRange = 10,
		EnemySpawnRate = 2,
		SnowstormIcicleAmount = NumberRange.new(25, 30),
		SnowstormIcicleRange = 20,
		SnowstormIcicleRate = 0.1,
		SnowstormIcicleStunRadius = 7,
		SnowstormIcicleStunUnitDamage = 100,
		SnowstormIcicleStunTime = NumberRange.new(5, 7),
		SnowstormIcicleAccuracy = 5,
		JumpPathsWhitelist = { 2, 3 }
	}
}