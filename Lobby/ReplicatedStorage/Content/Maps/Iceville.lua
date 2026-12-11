local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Iceville = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 11865715256,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371288278
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Iceville.Gamemodes = survivalSet

Iceville.MapType = Enum2.MapType.Standard
return Iceville