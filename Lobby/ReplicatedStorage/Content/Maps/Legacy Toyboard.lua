local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local LegacyToyboard = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 12885360857,
	Creator = { 16983447, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371305375
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
LegacyToyboard.Gamemodes = survivalSet

LegacyToyboard.MapType = Enum2.MapType.Standard
return LegacyToyboard