local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local OpulentRemains = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 126280151500082,
	Creator = { 74201783, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 100554413753964
}
local pvpSet = { [Enum2.Gamemode.PVP] = true }
OpulentRemains.Gamemodes = pvpSet

OpulentRemains.MapType = Enum2.MapType.Standard
return OpulentRemains