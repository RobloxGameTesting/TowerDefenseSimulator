local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Cataclysm = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 11865720970,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371271743
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Cataclysm.Gamemodes = survivalSet

Cataclysm.MapType = Enum2.MapType.Standard
return Cataclysm