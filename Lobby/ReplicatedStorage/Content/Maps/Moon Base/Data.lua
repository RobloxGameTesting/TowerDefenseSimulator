local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 5618702919,
	Creator = { 178596165, 53017915 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371292522
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Data.Gamemodes = survivalSet

Data.MapType = Enum2.MapType.Standard
return Data