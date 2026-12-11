local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2.25,
	HealthPerDifficulty = { Easy = 500, Mega = 900, Impossible = 1250 },
	MaxHealth = 2000,
	Reward = { Easy = 500, Mega = 1250, Impossible = 1250 },
	RewardThreshold = 0.25,
	Attributes = {},
	Description = "Acquiring armor from the Rune Forger tribe, the Korblox Warriors were fighters who yearned for battle. These warriors trained tirelessly, dueling daily, and showed utmost loyalty to The Empire. Although slow, these enemies are formidable opponents that have slaughtered countless Knights of Redcliff. "
}