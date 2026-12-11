local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local LaserStadium = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 97166303398107,
	Creator = { 74201783, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 18520285087
}
local pvpSet = { [Enum2.Gamemode.PVP] = true }
LaserStadium.Gamemodes = pvpSet

LaserStadium.MapType = Enum2.MapType.Standard
return LaserStadium