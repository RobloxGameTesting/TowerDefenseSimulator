local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 6,
	MaxHealth = 2000,
	HealthPerDifficulty = { Easy = 750, Hard = 2000, NilZone2 = 1500 },
	Reward = 2000,
	Attributes = {},
	Description = "Oh my, oh my! This poor actor was written off after their previous performance failed. Then, a \"glitch\" offered an unexpected opportunity. Time had slowed to a crawl and, in an instant, reversed to a moment before the supposed grand finale. They believed the show was finished, but moments later, their memories began to fade away."
}