local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local UnknownGarden = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 104016730356819,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = true,
	MapType = 0,
	MapId = 138604564663264
}
local hardcoreSet = { [Enum2.Gamemode.Hardcore] = true }
UnknownGarden.Gamemodes = hardcoreSet

UnknownGarden.MapType = Enum2.MapType.Standard
return UnknownGarden