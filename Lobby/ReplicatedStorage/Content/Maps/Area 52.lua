local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Area52 = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 13692382153,
	Creator = { 126989919 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371263255
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Area52.Gamemodes = survivalSet

Area52.MapType = Enum2.MapType.Community
return Area52