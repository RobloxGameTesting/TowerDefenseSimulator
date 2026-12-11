local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local SkyIslands = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 12885357819,
	Creator = { 74201783, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371301592
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
SkyIslands.Gamemodes = survivalSet

SkyIslands.MapType = Enum2.MapType.Standard
return SkyIslands