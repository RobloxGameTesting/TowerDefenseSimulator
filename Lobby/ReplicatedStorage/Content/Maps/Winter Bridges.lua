local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local WinterBridges = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 11865719895,
	Creator = { 32130096 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371308454
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
WinterBridges.Gamemodes = survivalSet

WinterBridges.MapType = Enum2.MapType.Standard
return WinterBridges