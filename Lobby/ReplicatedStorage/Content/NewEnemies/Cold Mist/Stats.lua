local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 4.75,
	Health = 200,
	HealthPerDifficulty = { Easy = 90, Hard = 350, Frost = 135 },
	Reward = { Easy = 125, Hard = 350, Frost = 135 },
	Attributes = { Enum2.Modifier.Hidden },
	Archived = true,
	Description = "Cold Mists haunt battlefields within the Frost Realm, feeding off fallen creatures' energy as they drift through the air on wisps of snow. Though they can phase through any being, although, living creatures touched by a Cold Mist will freeze from the inside out. Composed of extremely cold moisture, they appear almost invisible."
}