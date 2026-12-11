local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local TheHeavens = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 13692380716,
	Creator = { 1034943506 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371304205
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
TheHeavens.Gamemodes = survivalSet

TheHeavens.MapType = Enum2.MapType.Community
return TheHeavens