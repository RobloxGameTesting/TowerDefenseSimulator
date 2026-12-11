local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local SacredMountains = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 9063808909,
	Creator = { 41779999 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371300501
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
SacredMountains.Gamemodes = survivalSet

SacredMountains.MapType = Enum2.MapType.Standard
return SacredMountains