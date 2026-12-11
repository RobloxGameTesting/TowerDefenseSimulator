local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local HighlightedSection = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 18505780972,
	Creator = { 74201783, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 18520283986
}
local pvpSet = { [Enum2.Gamemode.PVP] = true }
HighlightedSection.Gamemodes = pvpSet

HighlightedSection.MapType = Enum2.MapType.Standard
return HighlightedSection