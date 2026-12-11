local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local DistantShapes = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 112276945632838,
	Creator = { 74201783, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 18520280428
}
local pvpSet = { [Enum2.Gamemode.PVP] = true }
DistantShapes.Gamemodes = pvpSet

DistantShapes.MapType = Enum2.MapType.Standard
return DistantShapes