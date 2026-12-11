local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local WreckedBattlefield = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 9063807191,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371309606
}
local set = { [Enum2.Gamemode.Hardcore] = true, [Enum2.Gamemode.Survival] = true }
WreckedBattlefield.Gamemodes = set

WreckedBattlefield.MapType = Enum2.MapType.Standard
return WreckedBattlefield