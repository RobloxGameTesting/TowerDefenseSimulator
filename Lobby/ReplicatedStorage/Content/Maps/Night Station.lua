local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local NightStation = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 5618704908,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 137371313905899
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
NightStation.Gamemodes = survivalSet

NightStation.MapType = Enum2.MapType.Standard
return NightStation