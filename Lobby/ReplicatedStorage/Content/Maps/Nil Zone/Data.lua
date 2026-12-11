local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Event,
	ImageID = 12368754168,
	Creator = { 16983447, 11643 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 132181292322686
}
local eventSet = { [Enum2.Gamemode.Event] = true }
Data.Gamemodes = eventSet

Data.MapType = Enum2.MapType.Exclusive
return Data