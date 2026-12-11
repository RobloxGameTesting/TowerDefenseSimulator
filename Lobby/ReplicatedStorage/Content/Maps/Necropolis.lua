local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Necropolis = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 11432650342,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371293739
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Necropolis.Gamemodes = survivalSet

Necropolis.MapType = Enum2.MapType.Standard
return Necropolis