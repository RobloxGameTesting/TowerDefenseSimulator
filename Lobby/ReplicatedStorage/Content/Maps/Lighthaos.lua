local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Lighthaos = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 115360288876206,
	Creator = { 13323714 },
	Gamemodes = 0,
	MapType = 0,
	MapId = 106928835590639
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Lighthaos.Gamemodes = survivalSet

Lighthaos.MapType = Enum2.MapType.Standard
return Lighthaos