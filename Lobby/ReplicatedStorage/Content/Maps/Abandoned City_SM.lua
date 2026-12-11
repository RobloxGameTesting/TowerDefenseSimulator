local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local AbandonedCitySM = {
	DisplayName = "Abandoned City",
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 12368754168,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	Skip = true,
	MapType = 0,
	MapId = 126272175803592
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
AbandonedCitySM.Gamemodes = survivalSet

AbandonedCitySM.MapType = Enum2.MapType.Standard
return AbandonedCitySM