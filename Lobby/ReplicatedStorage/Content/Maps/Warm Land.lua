local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local WarmLand = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 88485566239283,
	Creator = { 74201783, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 18520286277
}
local pvpSet = { [Enum2.Gamemode.PVP] = true }
WarmLand.Gamemodes = pvpSet

WarmLand.MapType = Enum2.MapType.Standard
return WarmLand