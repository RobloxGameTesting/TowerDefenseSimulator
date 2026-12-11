local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4,
	MaxHealth = 200,
	Attributes = { Enum2.Modifier.ExplosionImmune },
	Archived = true,
	Removed = true
}