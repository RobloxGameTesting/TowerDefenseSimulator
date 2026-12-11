local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local DesertedVillage = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 13841271778,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371276762
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
DesertedVillage.Gamemodes = survivalSet

DesertedVillage.MapType = Enum2.MapType.Standard
return DesertedVillage