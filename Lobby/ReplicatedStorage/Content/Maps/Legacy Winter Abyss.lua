local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local LegacyWinterAbyss = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 5891389160,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371308005
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
LegacyWinterAbyss.Gamemodes = survivalSet

LegacyWinterAbyss.MapType = Enum2.MapType.Standard
return LegacyWinterAbyss