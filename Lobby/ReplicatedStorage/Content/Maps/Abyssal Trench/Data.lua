local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 5618603237,
	Creator = { 85018312, 41524447 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371262352
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Data.Gamemodes = survivalSet

Data.MapType = Enum2.MapType.Standard
return Data