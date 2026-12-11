local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local LegacyRetroZone = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 5618706292,
	Creator = { 418716, 756022603 },
	Gamemodes = 0,
	MapType = 0,
	MapId = 15371298509
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
LegacyRetroZone.Gamemodes = survivalSet

LegacyRetroZone.MapType = Enum2.MapType.Community
return LegacyRetroZone