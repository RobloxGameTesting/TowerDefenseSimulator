local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Speed = 4,
	Defense = 20,
	HealthPerDifficulty = { Fallen = 150, PVP_highRanks = 60 },
	MaxHealth = 75,
	Reward = { Fallen = 180, PVP_highRanks = 100 },
	Attributes = { Enum2.Modifier.Hidden },
	Description = "Fallen Souls were the spirits of those who died before the curse took hold. The Queen's sacrifice broke down the wall between life and death, pulling these souls back into the now-corrupted realm. They drift through battlefields, unable to rest or return to the kingdom they once knew. They are nearly invisible — most people only feel a cold breeze as they pass by."
}