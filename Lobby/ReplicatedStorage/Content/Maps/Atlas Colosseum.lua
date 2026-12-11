local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local AtlasColosseum = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 13692381975,
	Creator = { 232240624 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371263694
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
AtlasColosseum.Gamemodes = survivalSet

AtlasColosseum.MapType = Enum2.MapType.Community
return AtlasColosseum