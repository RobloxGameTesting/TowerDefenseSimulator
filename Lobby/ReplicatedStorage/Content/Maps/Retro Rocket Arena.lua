local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local RetroRocketArena = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 88564903518759,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 100464669941701
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
RetroRocketArena.Gamemodes = survivalSet

RetroRocketArena.MapType = Enum2.MapType.Standard
return RetroRocketArena