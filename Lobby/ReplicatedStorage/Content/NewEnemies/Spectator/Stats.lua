local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4.5,
	MaxHealth = 450,
	Scale = 1.2,
	HealthPerDifficulty = { Easy = 600, Hard = 825 },
	Reward = { Easy = 650, Hard = 750 },
	Attributes = { Enum2.Modifier.Hidden },
	Description = "Righty finds the Spectators unsettling because when they were possessed by the Narrator, their bodies transformed into coal-black silhouettes. These ghostly figures haunt the theater's darkest corners, watching performances from the shadows while avoiding contact with anyone else."
}