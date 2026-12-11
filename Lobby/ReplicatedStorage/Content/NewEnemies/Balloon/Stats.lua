local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "It’s not entirely clear why they are tied to the balloon. Perhaps it was a cruel joke by the Mandrakes, but the Balloon is left stranded regardless. The Void army is organized for what its needs are and, as it turns out, the Balloons are incredibly useful in battle. At first the Void Caster simply stared at the hundreds bumping against one another in the Vault, but then praised the little bush Mandrakes for their ingenuity.",
	Shield = 50,
	Speed = 6,
	Health = 50,
	ShieldBrokenSpeed = 1.5,
	ShieldPerDifficulty = { Hard = 50, Easy = 40 },
	HealthPerDifficulty = { Hard = 50, Easy = 40 },
	Reward = { Hard = 25, Easy = 30 },
	Attributes = { Enum2.Modifier.Flying }
}