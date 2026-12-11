local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local HoneyValley = {
	Difficulty = Enum2.Difficulty.VeryEasy,
	ImageID = 13692503801,
	Creator = { 732475216 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371287671
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
HoneyValley.Gamemodes = survivalSet

HoneyValley.MapType = Enum2.MapType.Community
return HoneyValley