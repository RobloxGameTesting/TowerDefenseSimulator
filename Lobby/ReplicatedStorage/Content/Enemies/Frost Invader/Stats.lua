local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	ZombieType = "Frost",
	Speed = 4,
	MaxHealth = 3000,
	Attributes = { Enum2.Modifier.FreezeImmune },
	Archived = true
}