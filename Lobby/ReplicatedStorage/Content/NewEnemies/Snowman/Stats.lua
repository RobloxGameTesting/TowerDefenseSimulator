local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Scale = 1.1,
	Health = 15,
	Speed = 3.5,
	HealthPerDifficulty = { Easy = 35, Hard = 75, Frost = 60 },
	Reward = 60,
	Attributes = { Enum2.Modifier.HealthRegen },
	Description = "Snowmen are often found rolling balls of snow around fields of energized ice, hoping to create a friend. Being lonely creatures, they often roll snow balls as a group until more Snowmen are created. After some time, Snowmen will fight for dominance and entangle, becoming one giant Snow Golem. For fun, they seem to enjoy throwing snow balls at Frost Ravagers before running away."
}