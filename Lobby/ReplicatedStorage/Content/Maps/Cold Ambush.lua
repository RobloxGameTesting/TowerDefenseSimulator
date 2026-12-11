local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local ColdAmbush = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 6781953684,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371234383
}
local defendTheCenterSet = { [Enum2.Gamemode.DefendTheCenter] = true }
ColdAmbush.Gamemodes = defendTheCenterSet

ColdAmbush.MapType = Enum2.MapType.Standard
return ColdAmbush