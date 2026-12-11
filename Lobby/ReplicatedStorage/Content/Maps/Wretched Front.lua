local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local WretchedFront = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 90962222066323,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 100613036756745
}
local hardcoreSet = { [Enum2.Gamemode.Hardcore] = true }
WretchedFront.Gamemodes = hardcoreSet

WretchedFront.MapType = Enum2.MapType.Standard
return WretchedFront