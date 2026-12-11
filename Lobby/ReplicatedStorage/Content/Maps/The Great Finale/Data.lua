local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Event,
	ImageID = 12368754168,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371235868
}
local defendTheCenterSet = { [Enum2.Gamemode.DefendTheCenter] = true }
Data.Gamemodes = defendTheCenterSet

Data.MapType = Enum2.MapType.Exclusive
return Data