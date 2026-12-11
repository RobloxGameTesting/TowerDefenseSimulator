local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	ZombieType = "Frost",
	Speed = 1.5,
	MaxHealth = 80000,
	Attributes = { Enum2.Modifier.FreezeImmune },
	Archived = true,
	Removed = true
}