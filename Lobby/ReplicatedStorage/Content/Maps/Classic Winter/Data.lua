local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 17563191558,
	Creator = { 16983447 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 17428196063
}
local eventSet = { [Enum2.Gamemode.Event] = true }
Data.Gamemodes = eventSet

Data.MapType = Enum2.MapType.Exclusive
return Data