local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local TheHeights = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 14317453135,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = true,
	MapType = 0,
	MapId = 15371305016
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
TheHeights.Gamemodes = survivalSet

TheHeights.MapType = Enum2.MapType.Standard
return TheHeights