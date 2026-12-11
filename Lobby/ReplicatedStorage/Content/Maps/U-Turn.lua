local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local UTurn = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 12885359141,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371307276
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
UTurn.Gamemodes = survivalSet

UTurn.MapType = Enum2.MapType.Standard
return UTurn