local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local FarmLands = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 13841271650,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371282777
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
FarmLands.Gamemodes = survivalSet

FarmLands.MapType = Enum2.MapType.Standard
return FarmLands