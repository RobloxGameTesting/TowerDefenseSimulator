local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Shield = 15000,
	Speed = 2,
	MaxHealth = 20000,
	ZombieType = "Frost",
	Defense = 50,
	Attributes = { Enum2.Modifier.FreezeImmune },
	Archived = true
}