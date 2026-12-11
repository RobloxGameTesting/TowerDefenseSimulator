local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local TropicalIndustries = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 13699696429,
	Creator = { 74201783 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371305918
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
TropicalIndustries.Gamemodes = survivalSet

TropicalIndustries.MapType = Enum2.MapType.Standard
return TropicalIndustries