local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local DustyBridges = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 98829560713320,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 126762373888780
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
DustyBridges.Gamemodes = survivalSet

DustyBridges.MapType = Enum2.MapType.Standard
return DustyBridges