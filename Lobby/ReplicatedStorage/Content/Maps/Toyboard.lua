local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Toyboard = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 105609558215515,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 131642940844947
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Toyboard.Gamemodes = survivalSet

Toyboard.MapType = Enum2.MapType.Standard
return Toyboard