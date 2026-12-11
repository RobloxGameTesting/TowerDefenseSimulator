local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 11865720970,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 112953544732608
}
local halloween2025Set = { [Enum2.Gamemode.Halloween2025] = true }
Data.Gamemodes = halloween2025Set

Data.MapType = Enum2.MapType.Exclusive
return Data