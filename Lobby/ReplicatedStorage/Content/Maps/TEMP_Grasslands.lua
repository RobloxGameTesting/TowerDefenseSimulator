local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local TEMPGrasslands = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 9063805762,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	HideFromLogbook = true,
	MapType = 0,
	MapId = 15371285725
}
local set = { [Enum2.Gamemode.Survival] = true, [Enum2.Gamemode.EggHunt2024] = true }
TEMPGrasslands.Gamemodes = set

TEMPGrasslands.MapType = Enum2.MapType.Standard
return TEMPGrasslands