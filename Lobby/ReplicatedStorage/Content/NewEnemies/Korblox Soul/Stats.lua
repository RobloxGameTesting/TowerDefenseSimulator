local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 5,
	HealthPerDifficulty = { Easy = 40, Mega = 60, Impossible = 80 },
	MaxHealth = 6,
	Reward = { Easy = 40, Mega = 80, Impossible = 80 },
	Attributes = { Enum2.Modifier.Hidden },
	Description = "Korblox Souls are Serveabelum's slaves who perished while working in the Bubbling Pits. The chains they carry are remnants of the shackles that bound them in life, and the helmets they wear come from the ruins of the White Blind fortress. Even in death, they will serve The Korblox Empire. "
}