local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local HappyHomeOfRobloxia = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 13692381331,
	Creator = { 74201783 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371286214
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
HappyHomeOfRobloxia.Gamemodes = survivalSet

HappyHomeOfRobloxia.MapType = Enum2.MapType.Community
return HappyHomeOfRobloxia