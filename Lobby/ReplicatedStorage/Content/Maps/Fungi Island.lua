local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local FungiIsland = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 11432646623,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371285246
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
FungiIsland.Gamemodes = survivalSet

FungiIsland.MapType = Enum2.MapType.Standard
return FungiIsland