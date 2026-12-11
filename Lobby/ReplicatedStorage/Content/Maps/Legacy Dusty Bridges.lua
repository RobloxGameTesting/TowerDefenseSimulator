local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local LegacyDustyBridges = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 5891361517,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371280557
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
LegacyDustyBridges.Gamemodes = survivalSet

LegacyDustyBridges.MapType = Enum2.MapType.Standard
return LegacyDustyBridges