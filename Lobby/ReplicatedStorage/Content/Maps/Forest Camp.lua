local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local ForestCamp = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 11865714403,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371283116
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
ForestCamp.Gamemodes = survivalSet

ForestCamp.MapType = Enum2.MapType.Standard
return ForestCamp