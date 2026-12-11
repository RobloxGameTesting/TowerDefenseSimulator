local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local GrassIsle = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 9063805762,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371285725
}
local set = { [Enum2.Gamemode.Survival] = true, [Enum2.Gamemode.EggHunt2024] = true }
GrassIsle.Gamemodes = set

GrassIsle.MapType = Enum2.MapType.Standard
return GrassIsle