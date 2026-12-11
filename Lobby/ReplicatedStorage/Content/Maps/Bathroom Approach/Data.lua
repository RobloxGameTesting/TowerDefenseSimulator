local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 17563193250,
	Creator = { 16983447 },
	Gamemodes = 0,
	Active = true,
	MapType = 0,
	MapId = 92003886190430
}
local duckEventSet = { [Enum2.Gamemode.DuckEvent] = true }
Data.Gamemodes = duckEventSet

Data.MapType = Enum2.MapType.Exclusive
return Data