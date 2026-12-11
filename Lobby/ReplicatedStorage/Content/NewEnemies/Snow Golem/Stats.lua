local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Scale = 1.2,
	Speed = 4,
	MaxHealth = 200,
	HealthPerDifficulty = { Easy = 150, Hard = 300, Frost = 200 },
	Reward = { Easy = 200, Hard = 300, Frost = 320 },
	Attributes = { Enum2.Modifier.HealthRegen },
	Defense = 0,
	AmountSpawn = 2,
	Description = "Like the Snowman, the Snow Golem was created from energized ice debris found in the depths of the Frost Realm. These massive beings emerge when Snowmen, locked in battles for dominance, become consumed by their fury and merge into a single, towering Golem. When defeated, the Snowmen entangled are freed."
}