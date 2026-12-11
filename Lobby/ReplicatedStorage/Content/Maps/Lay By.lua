local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local LayBy = {
	Difficulty = Enum2.Difficulty.Insane,
	ImageID = 14317448882,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = true,
	MapType = 0,
	MapId = 15371289926
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
LayBy.Gamemodes = survivalSet

LayBy.MapType = Enum2.MapType.Standard
return LayBy