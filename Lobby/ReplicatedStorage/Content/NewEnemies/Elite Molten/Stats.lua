local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Health = 1000,
	Speed = 4,
	Attributes = { Enum2.Modifier.FireImmune, Enum2.Modifier.FreezeImmune },
	Reward = 1400
}