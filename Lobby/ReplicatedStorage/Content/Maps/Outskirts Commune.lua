local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local OutskirtsCommune = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 109946002558453,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 101750596149096
}
local hardcoreSet = { [Enum2.Gamemode.Hardcore] = true }
OutskirtsCommune.Gamemodes = hardcoreSet

OutskirtsCommune.MapType = Enum2.MapType.Standard
return OutskirtsCommune