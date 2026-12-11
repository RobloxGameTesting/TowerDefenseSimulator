local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3.5,
	HealthPerDifficulty = { Fallen = 400, PVP_highRanks = 150, SummerExperimental = 400 },
	MaxHealth = 400,
	Reward = { Fallen = 480, PVP_highRanks = 350, SummerExperimental = 200 },
	Defense = 60,
	Attributes = { Enum2.Modifier.FireImmune, Enum2.Modifier.FreezeImmune, Enum2.Modifier.StunImmune },
	Description = "Fallen Hazmats were created after the curse had taken hold over the kingdom. Unlike the other Fallen, the Hazmats are manifestations of the curse itself. They are more violent and unpredictable than other Fallen, driven by a hunger to prove their worth. Despite their chaotic nature, they remain loyal to the Fallen King and constantly search for powerful enemies to fight and cursed artifacts to bring to their master."
}