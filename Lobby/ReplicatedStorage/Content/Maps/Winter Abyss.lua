local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local WinterAbyss = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 109109572610228,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 109012119711758
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
WinterAbyss.Gamemodes = survivalSet

WinterAbyss.MapType = Enum2.MapType.Standard
return WinterAbyss