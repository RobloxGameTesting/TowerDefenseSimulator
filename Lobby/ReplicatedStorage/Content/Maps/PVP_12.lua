local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local PVP12 = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 18505783778,
	Creator = { 74201783, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 112134960474649
}
local pvpSet = { [Enum2.Gamemode.PVP] = true }
PVP12.Gamemodes = pvpSet

PVP12.MapType = Enum2.MapType.Standard
return PVP12