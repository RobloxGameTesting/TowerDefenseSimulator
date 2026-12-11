local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 0.75,
	MaxHealth = 150000,
	Reward = 700000,
	RewardThreshold = 0.05,
	Attributes = { Enum2.Modifier.Boss, Enum2.Modifier.StunImmune },
	ControllerStats = {
		laserRange = 22,
		laserAngle = 60,
		laserRadius = 10,
		laserDamage = 10,
		barrageLength = 5,
		laserCount = 4,
		spawnPeriod = 4,
		spawnOffset = 3,
		spawnCount = 20
	}
}