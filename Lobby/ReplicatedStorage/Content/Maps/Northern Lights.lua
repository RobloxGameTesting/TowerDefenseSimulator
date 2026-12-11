local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local NorthernLights = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 103614175938819,
	Creator = { 13323714 },
	Gamemodes = 0,
	MapType = 0,
	MapId = 95819826034134
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
NorthernLights.Gamemodes = survivalSet

NorthernLights.MapType = Enum2.MapType.Standard
return NorthernLights