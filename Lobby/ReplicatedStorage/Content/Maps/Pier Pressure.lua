local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local PierPressure = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 104318768656130,
	Creator = { 13323714 },
	Gamemodes = 0,
	MapType = 0,
	MapId = 106255299418003
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
PierPressure.Gamemodes = survivalSet

PierPressure.MapType = Enum2.MapType.Standard
return PierPressure