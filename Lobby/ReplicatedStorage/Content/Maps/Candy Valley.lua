local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local CandyValley = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 6781954108,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371266119
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
CandyValley.Gamemodes = survivalSet

CandyValley.MapType = Enum2.MapType.Standard
return CandyValley