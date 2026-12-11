local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local DesertOasis = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 104743195280148,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 95195466398357
}
local pvpSet = { [Enum2.Gamemode.PVP] = true }
DesertOasis.Gamemodes = pvpSet

DesertOasis.MapType = Enum2.MapType.Standard
return DesertOasis