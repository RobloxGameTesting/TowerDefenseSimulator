local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 2,
	MaxHealth = 17000,
	HealthPerDifficulty = { Easy = 1875, Hard = 5000 },
	Reward = 12500,
	Defense = 0,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	Description = "This actor dreamt of passing through a portal into a theater where an illuminated cube waited at its center. They could have sworn an impressive battle had taken place, but the closer they got to the memory, the more it faded away. Eventually, their daydream snapped to reality—sitting on a Ferris Wheel, overlooking the wooden bridges. "
}