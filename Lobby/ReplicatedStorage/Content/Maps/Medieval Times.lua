local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local MedievalTimes = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 12368756346,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371291307
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
MedievalTimes.Gamemodes = survivalSet

MedievalTimes.MapType = Enum2.MapType.Standard
return MedievalTimes