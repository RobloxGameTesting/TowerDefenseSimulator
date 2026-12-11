local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Insane,
	ImageID = 100609083805226,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 117658934881628
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Data.Gamemodes = survivalSet

Data.MapType = Enum2.MapType.Standard
return Data