local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	ZombieType = "Frost",
	Speed = 2,
	MaxHealth = 5000,
	Defense = 50,
	Attributes = { Enum2.Modifier.FreezeImmune },
	Archived = true,
	Removed = true
}