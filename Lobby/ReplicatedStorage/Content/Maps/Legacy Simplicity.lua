local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local LegacySimplicity = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 10404292015,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371301041
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
LegacySimplicity.Gamemodes = survivalSet

LegacySimplicity.MapType = Enum2.MapType.Community
return LegacySimplicity