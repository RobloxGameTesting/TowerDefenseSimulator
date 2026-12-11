local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local SummerCastle = {
	Difficulty = Enum2.Difficulty.VeryEasy,
	ImageID = 127628264526971,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 76086447631654
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
SummerCastle.Gamemodes = survivalSet

SummerCastle.MapType = Enum2.MapType.Standard
return SummerCastle