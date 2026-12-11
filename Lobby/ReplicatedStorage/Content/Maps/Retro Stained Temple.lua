local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local RetroStainedTemple = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 131117152640577,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 91331638663955
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
RetroStainedTemple.Gamemodes = survivalSet

RetroStainedTemple.MapType = Enum2.MapType.Standard
return RetroStainedTemple