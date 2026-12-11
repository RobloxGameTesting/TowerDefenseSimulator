local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Event,
	ImageID = 12368754168,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 103182102963692
}
local halloween2024Set = { [Enum2.Gamemode.Halloween2024] = true }
Data.Gamemodes = halloween2024Set

Data.MapType = Enum2.MapType.Exclusive
return Data