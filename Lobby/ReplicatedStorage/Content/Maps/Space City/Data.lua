local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Insane,
	ImageID = 112955338095501,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 91808869662322
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Data.Gamemodes = survivalSet

Data.MapType = Enum2.MapType.Standard
return Data