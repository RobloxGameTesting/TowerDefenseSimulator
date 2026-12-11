local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local ConstructionCrazy = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 5080134628,
	Creator = { 349687119 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371272863
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
ConstructionCrazy.Gamemodes = survivalSet

ConstructionCrazy.MapType = Enum2.MapType.Standard
return ConstructionCrazy