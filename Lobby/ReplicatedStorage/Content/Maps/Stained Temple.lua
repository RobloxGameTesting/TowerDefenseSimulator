local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local StainedTemple = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 14317451831,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371303705
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
StainedTemple.Gamemodes = survivalSet

StainedTemple.MapType = Enum2.MapType.Standard
return StainedTemple