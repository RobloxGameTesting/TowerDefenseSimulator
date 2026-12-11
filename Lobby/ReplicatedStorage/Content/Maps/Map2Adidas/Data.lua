local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 0,
	Creator = {},
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 130662176088556
}
local eventSet = { [Enum2.Gamemode.Event] = true }
Data.Gamemodes = eventSet

Data.MapType = Enum2.MapType.Exclusive
return Data