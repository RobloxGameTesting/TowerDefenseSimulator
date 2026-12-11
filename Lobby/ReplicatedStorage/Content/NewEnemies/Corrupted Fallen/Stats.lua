local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 7.5,
	HealthPerDifficulty = { Fallen = 1200, PVP_highRanks = 800, SummerExperimental = 800 },
	Health = 800,
	Reward = { Insane = 1350, Fallen = 1200, PVP_highRanks = 750, SummerExperimental = 400 },
	Attributes = { Enum2.Modifier.HealthRegen },
	Description = "Corrupted Fallen were both the King's and Queen's personal servants. They stood closest to her during the sacrifice and witnessed her final moments. The corruption crawls across their bodies, slowly consuming them as time moves on. It doesn't seem that they are bothered by this, but regular Fallen tend to stay away from them."
}