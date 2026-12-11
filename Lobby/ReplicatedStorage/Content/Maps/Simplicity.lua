local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Simplicity = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 90779075120042,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 135194075041257
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Simplicity.Gamemodes = survivalSet

Simplicity.MapType = Enum2.MapType.Standard
return Simplicity