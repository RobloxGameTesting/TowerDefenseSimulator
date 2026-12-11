local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Scale = 1.35,
	DisplayName = "Healing Beacon",
	Speed = 20,
	Health = 1,
	Reward = 0,
	HealRate = 1100,
	HealRadius = 8,
	HealTickRate = 0.1,
	Lifetime = 6,
	Attributes = { Enum2.Modifier.Invincible, Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune }
}