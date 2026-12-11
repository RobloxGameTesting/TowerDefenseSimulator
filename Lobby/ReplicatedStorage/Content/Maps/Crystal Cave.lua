local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local CrystalCave = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 14317447733,
	Creator = { 55883152, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371273927
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
CrystalCave.Gamemodes = survivalSet

CrystalCave.MapType = Enum2.MapType.Standard
return CrystalCave