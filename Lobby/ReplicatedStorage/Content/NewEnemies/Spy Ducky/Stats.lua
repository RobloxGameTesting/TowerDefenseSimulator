local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "Spy Ducky is a ghost, a mystery. He changes disguises faster than one could quack. Infiltrating the highest level of government secrets and being internationally wanted for espionage, Spy Ducky could be a villain in his own right. He could be anywhere, anything, anyone. Spy Ducky could even be you.",
	Speed = 4,
	HealthPerDifficulty = { Hard = 250, Easy = 125 },
	Health = 10,
	Reward = { Hard = 375, Easy = 375 },
	Attributes = { Enum2.Modifier.Hidden }
}