local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local RetroCrossroads = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 125290440417685,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 129172987869340
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
RetroCrossroads.Gamemodes = survivalSet

RetroCrossroads.MapType = Enum2.MapType.Standard
return RetroCrossroads