local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local SpringFever = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 12885356459,
	Creator = { 86914525, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371303163
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
SpringFever.Gamemodes = survivalSet

SpringFever.MapType = Enum2.MapType.Standard
return SpringFever