local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local AbandonedCity = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 12368754168,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371261743
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
AbandonedCity.Gamemodes = survivalSet

AbandonedCity.MapType = Enum2.MapType.Standard
return AbandonedCity