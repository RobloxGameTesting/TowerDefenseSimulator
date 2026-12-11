local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local PlasticCluster = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 18505774232,
	Creator = { 74201783, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 18520291106
}
local pvpSet = { [Enum2.Gamemode.PVP] = true }
PlasticCluster.Gamemodes = pvpSet

PlasticCluster.MapType = Enum2.MapType.Standard
return PlasticCluster