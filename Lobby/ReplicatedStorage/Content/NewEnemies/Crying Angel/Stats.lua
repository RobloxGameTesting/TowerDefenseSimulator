local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4.5,
	MaxHealth = 350,
	HealthPerDifficulty = { Easy = 125, Hard = 250, Frost = 350 },
	Reward = { Easy = 125, Hard = 250, Frost = 350 },
	Attributes = { Enum2.Modifier.Flying },
	Archived = true,
	Description = "The Crying Angel is a follower of the Frost Spirit. It is created when devoted members of the Frost Army undergoes handpicked transformation. Through the Frost Spirit's will, any creature can become one of these aerial beings adorned with chains, wings, and the Follower’s Halo. These transformed creatures now circle above the Frost Spirit's cathedral-like castle, tirelessly waiting for their next orders."
}