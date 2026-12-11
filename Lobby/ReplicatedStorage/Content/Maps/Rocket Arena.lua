local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local RocketArena = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 6781958162,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371299419
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
RocketArena.Gamemodes = survivalSet

RocketArena.MapType = Enum2.MapType.Standard
return RocketArena