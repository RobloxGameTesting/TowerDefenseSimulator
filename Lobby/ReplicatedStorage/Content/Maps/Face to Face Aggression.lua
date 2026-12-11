local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local FaceToFaceAggression = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 18505783778,
	Creator = { 74201783, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 18520281608
}
local pvpSet = { [Enum2.Gamemode.PVP] = true }
FaceToFaceAggression.Gamemodes = pvpSet

FaceToFaceAggression.MapType = Enum2.MapType.Standard
return FaceToFaceAggression