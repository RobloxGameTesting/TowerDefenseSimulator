local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local RetroTheHeights = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 83595012325726,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 125516620674133
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
RetroTheHeights.Gamemodes = survivalSet

RetroTheHeights.MapType = Enum2.MapType.Standard
return RetroTheHeights