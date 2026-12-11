local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local LegacyGildedPath = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 10404289082,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371284787
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
LegacyGildedPath.Gamemodes = survivalSet

LegacyGildedPath.MapType = Enum2.MapType.Standard
return LegacyGildedPath