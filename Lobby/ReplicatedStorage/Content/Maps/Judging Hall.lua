local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local JudgingHall = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 122981934962452,
	Creator = { 74201783, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 18520282883
}
local pvpSet = { [Enum2.Gamemode.PVP] = true }
JudgingHall.Gamemodes = pvpSet

JudgingHall.MapType = Enum2.MapType.Standard
return JudgingHall