local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Insane,
	ImageID = 14317450513,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = true,
	MapType = 0,
	MapId = 15371265666
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Data.Gamemodes = survivalSet

Data.MapType = Enum2.MapType.Standard
return Data