local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local FourSeasons = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 12368755397,
	Creator = { 323253611, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371283810
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
FourSeasons.Gamemodes = survivalSet

FourSeasons.MapType = Enum2.MapType.Standard
return FourSeasons