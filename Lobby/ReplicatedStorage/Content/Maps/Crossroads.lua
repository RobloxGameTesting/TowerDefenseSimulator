local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Crossroads = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 11865711869,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371273410
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Crossroads.Gamemodes = survivalSet

Crossroads.MapType = Enum2.MapType.Standard
return Crossroads