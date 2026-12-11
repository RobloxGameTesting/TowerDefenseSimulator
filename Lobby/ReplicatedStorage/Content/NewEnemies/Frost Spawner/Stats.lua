local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 10,
	MaxHealth = 0,
	Reward = 0,
	PathPoints = { ApcPath1 = {}, ApcPath2 = {}, ApcPath3 = {}, ApcPath4 = {} },
	Attributes = {
		Enum2.Modifier.Ignore,
		Enum2.Modifier.God,
		Enum2.Modifier.FreezeImmune,
		Enum2.Modifier.FireImmune,
		Enum2.Modifier.StunImmune
	},
	Description = "The Frost Spawner used in Outpost 32 to take down the Outpost's defenses. How did you get this anyways?!?"
}