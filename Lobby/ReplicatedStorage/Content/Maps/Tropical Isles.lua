local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local TropicalIsles = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 10480306859,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371306500
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
TropicalIsles.Gamemodes = survivalSet

TropicalIsles.MapType = Enum2.MapType.Standard
return TropicalIsles