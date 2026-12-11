local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Meltdown = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 11865716345,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371291861
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Meltdown.Gamemodes = survivalSet

Meltdown.MapType = Enum2.MapType.Standard
return Meltdown