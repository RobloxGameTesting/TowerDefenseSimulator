local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local RetroLighthouse = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 93082548425545,
	Creator = { 33214695 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 95931077779743
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
RetroLighthouse.Gamemodes = survivalSet

RetroLighthouse.MapType = Enum2.MapType.Standard
return RetroLighthouse