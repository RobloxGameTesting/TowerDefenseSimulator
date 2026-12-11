local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local SugarRush = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 18974722207,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 18974743758
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
SugarRush.Gamemodes = survivalSet

SugarRush.MapType = Enum2.MapType.Standard
return SugarRush