local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Speed = 3,
	Health = 5000,
	Defense = 0,
	Reward = 5000,
	Attributes = { Enum2.Modifier.Flying, Enum2.Modifier.HealthRegen },
	Description = "Fallen Angels were the kingdom's most devoted followers, blessed by Two X himself for their unwavering faith. They served as spiritual guardians, their presence bringing comfort to all who saw them. However, the Queen's sacrifice corrupted their blessings and tarnished their purity. As the curse consumed them, it became a symbol that their kingdom truly died."
}